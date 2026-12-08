import os
import json
import getpass
from history import History
from vault import Vault
from engine import launch
import tkinter as tk
from tkinter import ttk, messagebox, simpledialog, filedialog
from pathlib import Path
from repository import Repository

def main():
    folder = Path(os.environ.get("LOCALAPPDATA", str(Path.home()))) / "DIAN" / "ProfessionalV2"
    folder.mkdir(parents=True, exist_ok=True)
    repo = Repository(folder / "data.sqlite")
    history = History(folder / "data.sqlite")
    vault = Vault(folder / "data.sqlite")
    root = tk.Tk()
    root.title("DIAN EasyDesk Professional - Development Preview")
    root.geometry("1000x600")
    root.minsize(760, 420)
    settings_path = folder / 'settings.json'
    try:
        saved = json.loads(settings_path.read_text(encoding='utf-8'))
        saved_path = saved.get('client_path', '') if isinstance(saved, dict) else ''
    except (OSError, ValueError):
        saved_path = ''
    client = tk.StringVar(value=saved_path if isinstance(saved_path, str) else '')
    def select_client():
        chosen = filedialog.askopenfilename(filetypes=[('Executable','*.exe')])
        if not chosen:
            return
        try:
            tmp = settings_path.with_suffix('.tmp')
            tmp.write_text(json.dumps({'client_path': chosen}), encoding='utf-8')
            tmp.replace(settings_path)
            client.set(chosen)
        except OSError as exc:
            messagebox.showerror('DIAN', str(exc), parent=root)
    query = tk.StringVar()
    favorites = tk.BooleanVar()
    bar = ttk.Frame(root, padding=12)
    bar.pack(fill="x")
    ttk.Label(bar, text="DIAN EasyDesk Professional", font=("Segoe UI", 18)).pack(side="left")
    ttk.Button(bar, text="Select RustDesk", command=select_client).pack(side="right")
    filters = ttk.Frame(root, padding=8)
    filters.pack(fill="x")
    ttk.Label(filters, text="Search").pack(side="left")
    ttk.Entry(filters, textvariable=query).pack(side="left", fill="x", expand=True)
    ttk.Checkbutton(filters, text="Favorites", variable=favorites).pack(side="right")
    panes = ttk.Panedwindow(root, orient="horizontal")
    panes.pack(fill="both", expand=True, padx=10, pady=10)
    companies = ttk.Treeview(panes, columns=("name",), show="headings", selectmode="browse")
    companies.heading("name", text="Companies")
    devices = ttk.Treeview(panes, columns=("company","name","peer","favorite"), show="headings", selectmode="browse")
    for key in ("company","name","peer","favorite"):
        devices.heading(key,text=key.title())
        devices.column(key,width=120)
    panes.add(companies, weight=1)
    panes.add(devices, weight=3)
    def selected(tree):
        return int(tree.selection()[0]) if tree.selection() else None
    def refresh_devices(*_):
        devices.delete(*devices.get_children())
        for d in repo.devices(query.get(), selected(companies), favorites.get()):
            devices.insert("", "end", iid=str(d["id"]), values=(d["company_name"],d["name"],d["peer_id"],"Yes" if d["favorite"] else ""))
    def refresh():
        old = selected(companies)
        companies.delete(*companies.get_children())
        for c in repo.companies():
            companies.insert("", "end", iid=str(c["id"]), values=(c["name"],))
        if old is not None and companies.exists(str(old)):
            companies.selection_set(str(old))
        refresh_devices()
    def safe(fn):
        try:
            fn()
        except Exception as exc:
            messagebox.showerror("DIAN", str(exc), parent=root)
    def company_edit(edit=False):
        cid = selected(companies) if edit else None
        if edit and cid is None: return
        old = next((c for c in repo.companies() if c["id"] == cid), None)
        name = simpledialog.askstring("Company","Name",initialvalue=old["name"] if old else "",parent=root)
        if name is None: return
        notes = simpledialog.askstring("Company","Notes",initialvalue=old["notes"] if old else "",parent=root)
        if notes is None: return
        repo.save_company(name,notes,cid)
        refresh()
    def device_edit(edit=False):
        did = selected(devices) if edit else None
        if edit and did is None: return
        old = next((d for d in repo.devices() if d["id"] == did),None)
        cid = old["company_id"] if old else selected(companies)
        if cid is None:
            messagebox.showinfo("DIAN","Select a company first."); return
        name = simpledialog.askstring("Device","Name",initialvalue=old["name"] if old else "",parent=root)
        if name is None: return
        peer = simpledialog.askstring("Device","RustDesk ID",initialvalue=old["peer_id"] if old else "",parent=root)
        if peer is None: return
        notes = simpledialog.askstring("Device","Notes",initialvalue=old["notes"] if old else "",parent=root)
        if notes is None: return
        repo.save_device(cid,name,peer,notes,bool(old["favorite"]) if old else False,did)
        refresh_devices()
    def remove(tree, fn):
        key = selected(tree)
        if key is not None and messagebox.askyesno("DIAN","Delete selected record?",parent=root):
            fn(key); refresh()
    def current_device():
        return next((d for d in repo.devices() if d["id"] == selected(devices)),None)
    def toggle():
        d = current_device()
        if d:
            repo.save_device(d["company_id"],d["name"],d["peer_id"],d["notes"],not d["favorite"],d["id"])
            refresh_devices()
    def connect():
        d = current_device()
        if not d: return
        exe = Path(client.get())
        if not exe.is_file() or exe.suffix.lower() != ".exe":
            raise ValueError("Select a trusted full RustDesk executable first.")
        if not messagebox.askyesno("DIAN","Launch authorized connection using the selected client?",parent=root): return
        exe = exe.resolve()
        request_id = history.record(d["company_name"], d["name"], d["peer_id"], getpass.getuser())
        try:
            launch(str(exe), d["peer_id"])
        except Exception:
            history.outcome(request_id, "LaunchFailed")
            raise
        history.outcome(request_id, "LaunchRequested")
        messagebox.showinfo("DIAN","Launch requested. Session is not verified.",parent=root)
    def manage_password():
        d = current_device()
        if not d:
            messagebox.showinfo("DIAN","Select a device first.",parent=root)
            return
        win = tk.Toplevel(root)
        win.title("Connection password")
        win.transient(root)
        ttk.Label(win,text=d["name"],padding=12).pack()
        status = tk.StringVar()
        def refresh_status():
            status.set("Encrypted password stored" if vault.has(d["id"]) else "Ask in RustDesk")
        ttk.Label(win,textvariable=status,padding=8).pack()
        def save():
            password = simpledialog.askstring("DIAN","New password",show="*",parent=win)
            if password is not None:
                vault.save(d["id"],password)
                refresh_status()
        def remove_password():
            if messagebox.askyesno("DIAN","Remove saved password?",parent=win):
                vault.remove(d["id"])
                refresh_status()
        ttk.Button(win,text="Save / replace password",command=lambda:safe(save)).pack(fill="x",padx=12,pady=4)
        ttk.Button(win,text="Ask in RustDesk (remove saved password)",command=lambda:safe(remove_password)).pack(fill="x",padx=12,pady=4)
        ttk.Label(win,text="Automatic password delivery is not enabled.",padding=12).pack()
        refresh_status()
    ttk.Button(bar,text="Password",command=lambda:safe(manage_password)).pack(side="right")
    def show_history():
        win = tk.Toplevel(root)
        win.title("Connection request history")
        win.geometry("950x420")
        fields = ("requested_at","company","device","peer_id","operator","state","notes")
        tree = ttk.Treeview(win, columns=fields, show="headings", selectmode="browse")
        for field in fields:
            tree.heading(field,text=field.replace("_"," ").title())
            tree.column(field,width=125)
        scroll = ttk.Scrollbar(win,orient="vertical",command=tree.yview)
        tree.configure(yscrollcommand=scroll.set)
        scroll.pack(side="right",fill="y")
        tree.pack(fill="both",expand=True)
        def reload():
            tree.delete(*tree.get_children())
            for item in history.recent():
                tree.insert("", "end", iid=str(item["id"]), values=tuple(item[f] for f in fields))
        def edit_note():
            key = selected(tree)
            if key is None: return
            note = simpledialog.askstring("History","Notes",initialvalue=tree.item(str(key),"values")[-1],parent=win)
            if note is not None:
                history.note(key,note)
                reload()
        ttk.Button(win,text="Edit note",command=lambda:safe(edit_note)).pack(side="left")
        ttk.Button(win,text="Refresh",command=lambda:safe(reload)).pack(side="left")
        reload()
    ttk.Button(bar,text="History",command=lambda:safe(show_history)).pack(side="right")
    actions = ttk.Frame(root,padding=8)
    actions.pack(fill="x")
    for title,fn in [("New company",company_edit),("Edit company",lambda:company_edit(True)),("Delete company",lambda:remove(companies,repo.delete_company)),("All devices",lambda:(companies.selection_remove(*companies.selection()),refresh_devices())),("New device",device_edit),("Edit device",lambda:device_edit(True)),("Delete device",lambda:remove(devices,repo.delete_device)),("Favorite",toggle),("Connect",connect)]:
        ttk.Button(actions,text=title,command=lambda f=fn:safe(f)).pack(side="left",padx=2)
    companies.bind("<<TreeviewSelect>>",refresh_devices)
    query.trace_add("write",refresh_devices)
    favorites.trace_add("write",refresh_devices)
    refresh()
    try:
        root.mainloop()
    finally:
        vault.close()
        history.close()
        repo.close()

if __name__ == "__main__":
    main()
