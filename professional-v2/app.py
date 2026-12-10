import os
import json
import getpass
from history import History
from vault import Vault
from engine import RequestGuard
import tkinter as tk
from tkinter import ttk, messagebox, simpledialog, filedialog
from pathlib import Path
from repository import Repository

def main(smoke=False, data_dir=None, require_bundled_client=False):
    folder = Path(data_dir) if data_dir is not None else Path(os.environ.get("LOCALAPPDATA", str(Path.home()))) / "DIAN" / "ProfessionalV2"
    folder.mkdir(parents=True, exist_ok=True)
    repo = Repository(folder / "data.sqlite")
    history = History(folder / "data.sqlite")
    vault = Vault(folder / "data.sqlite")
    root = tk.Tk()
    root.title("DIAN EasyDesk Professional - Development Preview 0.1")
    brand_icon = tk.PhotoImage(width=32,height=32)
    brand_icon.put("#102333",to=(0,0,32,32))
    brand_icon.put("#159d85",to=(3,5,29,24))
    brand_icon.put("#102333",to=(6,8,26,21))
    brand_icon.put("#5eead4",to=(10,12,22,15))
    brand_icon.put("#159d85",to=(14,24,18,28))
    brand_icon.put("#159d85",to=(9,28,23,30))
    root.iconphoto(True,brand_icon)
    root.brand_icon = brand_icon
    root.geometry("1180x720")
    root.configure(bg="#102333")
    style = ttk.Style(root)
    style.theme_use("clam")
    style.configure(".", font=("Segoe UI", 10), background="#102333", foreground="#e6f0f5")
    style.configure("TButton", padding=8, background="#244458", foreground="#ffffff")
    style.map("TButton", background=[("active","#087f75")])
    style.configure("Treeview", background="#193548", fieldbackground="#193548", foreground="#e6f0f5", rowheight=32)
    style.map("Treeview", background=[("selected","#087f75")], foreground=[("selected","#ffffff")])
    style.configure("Treeview.Heading", background="#244458", foreground="#ffffff", padding=8)
    style.configure("TEntry", fieldbackground="#e6f0f5", foreground="#102333")
    style.configure("Card.TFrame", background="#193548")
    style.configure("Card.TLabel", background="#193548", foreground="#e6f0f5")
    style.configure("Metric.TLabel", background="#193548", foreground="#5eead4", font=("Segoe UI",24,"bold"))
    root.minsize(760, 420)
    settings_path = folder / 'settings.json'
    try:
        saved = json.loads(settings_path.read_text(encoding='utf-8'))
        saved_path = saved.get('client_path', '') if isinstance(saved, dict) else ''
    except (OSError, ValueError):
        saved_path = ''
    if not isinstance(locals().get("saved"), dict):
        saved = {}
    # Prefer an explicitly selected client; otherwise discover a side-by-side full client.
    import sys
    base = Path(sys.executable).parent if getattr(sys,"frozen",False) else Path(__file__).parent
    bundled = base / "DIAN-Remote-Full.exe"
    initial_client = saved_path if isinstance(saved_path,str) else ""
    if (not initial_client or not Path(initial_client).is_file()) and bundled.is_file():
        initial_client = str(bundled)
    client = tk.StringVar(value=initial_client)
    def persist_settings(**changes):
        updated = dict(saved)
        updated.update(changes)
        tmp = settings_path.with_suffix('.tmp')
        tmp.write_text(json.dumps(updated), encoding='utf-8')
        tmp.replace(settings_path)
        saved.update(changes)
    def select_client():
        chosen = filedialog.askopenfilename(filetypes=[('Executable','*.exe')])
        if not chosen:
            return
        try:
            persist_settings(client_path=chosen)
            client.set(chosen)
        except OSError as exc:
            messagebox.showerror('DIAN', str(exc), parent=root)
    def apply_theme(light):
        bg, panel, fg, button = ("#edf3f7","#ffffff","#173447","#dce8ef") if light else ("#102333","#193548","#e6f0f5","#244458")
        root.configure(bg=bg)
        style.configure(".", background=bg, foreground=fg)
        style.configure("TButton", background=button, foreground=fg)
        style.configure("Treeview", background=panel, fieldbackground=panel, foreground=fg)
        style.configure("Treeview.Heading", background=button, foreground=fg)
        style.configure("Card.TFrame", background=panel)
        style.configure("Card.TLabel", background=panel, foreground=fg)
        style.configure("Metric.TLabel", background=panel, foreground="#087f75" if light else "#5eead4")
    def toggle_theme():
        light = root.cget("bg") == "#102333"
        try:
            persist_settings(theme="light" if light else "dark")
            apply_theme(light)
        except OSError as exc:
            messagebox.showerror("DIAN",str(exc),parent=root)
    apply_theme(saved.get("theme") == "light")
    language = saved.get("language", "fa")
    rtl = language == "fa"
    from tkinter import font as tkfont
    # Optional licensed font distributed alongside the portable executable.
    if os.name == "nt":
        import ctypes
        font_path = base / "fonts" / "Vazirmatn-Regular.ttf"
        if font_path.is_file():
            ctypes.windll.gdi32.AddFontResourceExW(str(font_path),0x10,0)
    available_fonts = set(tkfont.families(root))
    family = next((name for name in ("Vazirmatn","Tahoma","Segoe UI") if name in available_fonts), "Segoe UI") if rtl else "Segoe UI"
    style.configure(".", font=(family,10))
    style.configure("Metric.TLabel",font=(family,24,"bold"))
    translations = {"Companies":"شرکت‌ها","Devices":"سیستم‌ها","Favorites":"علاقه‌مندی‌ها","Search":"جستجو","Select RustDesk":"انتخاب کلاینت","Light / Dark":"روشن / تاریک","New company":"شرکت جدید","Edit company":"ویرایش شرکت","Delete company":"حذف شرکت","All devices":"همه سیستم‌ها","New device":"سیستم جدید","Edit device":"ویرایش سیستم","Delete device":"حذف سیستم","Favorite":"علاقه‌مندی","Connect":"اتصال","Password":"رمز اتصال","History":"تاریخچه","Company":"شرکت","Device":"سیستم","Name":"نام","Notes":"یادداشت","RustDesk ID":"شناسه ارتباطی","Yes":"بله","Edit note":"ویرایش یادداشت","Refresh":"بازخوانی"}
    translations.update({"Select a company first.":"ابتدا یک شرکت انتخاب کنید.","Delete selected record?":"رکورد انتخاب‌شده حذف شود؟","Select a trusted full RustDesk executable first.":"ابتدا فایل اجرایی معتبر کلاینت کامل RustDesk را انتخاب کنید.","Launch authorized connection using the selected client?":"درخواست اتصال مجاز با کلاینت انتخاب‌شده ارسال شود؟","Launch requested. Session is not verified.":"درخواست اتصال ارسال شد؛ برقراری جلسه هنوز تأیید نشده است.","Select a device first.":"ابتدا یک سیستم انتخاب کنید.","Connection password":"رمز اتصال","Encrypted password stored":"رمز به‌صورت رمزنگاری‌شده ذخیره شده است","Ask in RustDesk":"ورود رمز در RustDesk","New password":"رمز جدید","Remove saved password?":"رمز ذخیره‌شده حذف شود؟","Save / replace password":"ذخیره یا جایگزینی رمز","Ask in RustDesk (remove saved password)":"حذف رمز ذخیره‌شده","Automatic password delivery is not enabled.":"ارسال خودکار رمز فعال نیست.","Connection request history":"تاریخچه درخواست‌های اتصال","Requested At":"زمان درخواست","Peer Id":"شناسه ارتباطی","Operator":"کارشناس","State":"وضعیت","Peer":"شناسه ارتباطی"})
    def tr(value):
        return translations.get(value,value) if language == "fa" else value
    def switch_language():
        try:
            persist_settings(language="en" if language == "fa" else "fa")
            messagebox.showinfo("DIAN","Restart DIAN to apply language / برای اعمال زبان برنامه را دوباره اجرا کنید.",parent=root)
        except OSError as exc:
            messagebox.showerror("DIAN",str(exc),parent=root)
    query = tk.StringVar()
    favorites = tk.BooleanVar()
    bar = ttk.Frame(root, padding=12)
    bar.pack(fill="x")
    ttk.Label(bar, text="DIAN EasyDesk Professional", font=(family, 18)).pack(side="right" if rtl else "left")
    tools_bar = ttk.Frame(root,padding=(12,0,12,6))
    tools_bar.pack(fill="x")
    ttk.Button(tools_bar, text=tr("Select RustDesk"), command=select_client).pack(side="right")
    client_status = tk.StringVar()
    def update_client_status(*args):
        path = Path(client.get())
        ready = path.is_file() and path.suffix.lower() == ".exe"
        client_status.set(("کلاینت انتخاب شده؛ اتصال تأیید نشده" if ready else "کلاینت ارتباطی انتخاب نشده") if rtl else ("Client selected; connection unverified" if ready else "No connection client selected"))
    client.trace_add("write",update_client_status)
    update_client_status()
    ttk.Label(bar,textvariable=client_status).pack(side="left" if rtl else "right")
    metrics = ttk.Frame(root,padding=10)
    metrics.pack(fill="x")
    counts = [tk.StringVar(value="0") for _ in range(3)]
    for index, label in enumerate(("Companies","Devices","Favorites")):
        card = ttk.Frame(metrics,style="Card.TFrame",padding=14)
        card.pack(side="right" if rtl else "left",fill="x",expand=True,padx=4)
        ttk.Label(card,text=tr(label),style="Card.TLabel").pack(anchor="e" if rtl else "w")
        ttk.Label(card,textvariable=counts[index],style="Metric.TLabel").pack(anchor="e" if rtl else "w")
    def update_counts():
        counts[0].set(str(len(repo.companies())))
        counts[1].set(str(len(repo.devices())))
        counts[2].set(str(len(repo.devices(favorites_only=True))))
    ttk.Button(tools_bar,text=tr("Light / Dark"),command=toggle_theme).pack(side="right")
    ttk.Button(tools_bar,text="FA / EN",command=switch_language).pack(side="right")
    filters = ttk.Frame(root, padding=8)
    filters.pack(fill="x")
    ttk.Label(filters, text=tr("Search")).pack(side="right" if rtl else "left")
    ttk.Entry(filters, textvariable=query, justify="right" if language == "fa" else "left").pack(side="right" if rtl else "left", fill="x", expand=True)
    ttk.Checkbutton(filters, text=tr("Favorites"), variable=favorites).pack(side="left" if rtl else "right")
    panes = ttk.Panedwindow(root, orient="horizontal")
    panes.pack(fill="both", expand=True, padx=10, pady=10)
    companies = ttk.Treeview(panes, columns=("name",), show="headings", selectmode="browse")
    companies.heading("name", text=tr("Companies"))
    devices = ttk.Treeview(panes, columns=("company","name","peer","favorite"), show="headings", selectmode="browse")
    if rtl:
        devices.configure(displaycolumns=("favorite","peer","name","company"))
    for key in ("company","name","peer","favorite"):
        devices.heading(key,text=tr(key.title()),anchor="e" if language == "fa" else "w")
        devices.column(key,width=120,anchor="e" if language == "fa" else "w")
    if language == "fa":
        panes.add(devices, weight=3)
        panes.add(companies, weight=1)
        companies.heading("name",anchor="e")
        companies.column("name",anchor="e")
    else:
        panes.add(companies, weight=1)
        panes.add(devices, weight=3)
    def selected(tree):
        return int(tree.selection()[0]) if tree.selection() else None
    def refresh_devices(*_):
        update_counts()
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
    def record_form(title, fields, on_save):
        win = tk.Toplevel(root)
        win.title(tr(title))
        win.transient(root)
        win.resizable(True, False)
        win.columnconfigure(0, weight=1)
        win.columnconfigure(1, weight=1)
        values = {}
        rtl = language == "fa"
        first = None
        for row, (key, label, initial) in enumerate(fields):
            ttk.Label(win,text=tr(label)).grid(row=row,column=1 if rtl else 0,sticky="e" if rtl else "w",padx=12,pady=8)
            var = tk.StringVar(value=initial)
            values[key] = var
            if key == "company":
                entry = ttk.Combobox(win,textvariable=var,values=[c["name"] for c in repo.companies()],state="readonly",width=36,justify="right" if rtl else "left")
            else:
                entry = ttk.Entry(win,textvariable=var,width=38,justify="right" if rtl and key != "peer" else "left")
            entry.grid(row=row,column=0 if rtl else 1,sticky="ew",padx=12,pady=8)
            if first is None: first = entry
        def submit():
            try:
                on_save({key:var.get() for key,var in values.items()})
            except Exception as exc:
                messagebox.showerror("DIAN",str(exc),parent=win)
                return
            win.destroy()
        buttons = ttk.Frame(win,padding=10)
        buttons.grid(row=len(fields),column=0,columnspan=2,sticky="ew")
        ttk.Button(buttons,text="ذخیره" if rtl else "Save",command=submit).pack(side="right",padx=4)
        ttk.Button(buttons,text="انصراف" if rtl else "Cancel",command=win.destroy).pack(side="right",padx=4)
        win.bind("<Escape>",lambda event:win.destroy())
        win.bind("<Return>",lambda event:submit())
        win.grab_set()
        if first is not None: first.focus_set()
        return win, values, submit
    def company_edit(edit=False):
        cid = selected(companies) if edit else None
        if edit and cid is None: return
        old = next((c for c in repo.companies() if c["id"] == cid), None)
        def save(data):
            repo.save_company(data["name"],data["notes"],cid)
            refresh()
        return record_form("Edit company" if edit else "New company",[
            ("name","Name",old["name"] if old else ""),
            ("notes","Notes",old["notes"] if old else "")],save)
    def device_edit(edit=False):
        did = selected(devices) if edit else None
        if edit and did is None: return
        old = next((d for d in repo.devices() if d["id"] == did),None)
        cid = old["company_id"] if old else selected(companies)
        available = {c["name"]:c["id"] for c in repo.companies()}
        if not available:
            messagebox.showinfo("DIAN",tr("Select a company first."),parent=root)
            return
        initial_company = next((name for name,key in available.items() if key == cid),next(iter(available)))
        def save(data):
            repo.save_device(available[data["company"]],data["name"],data["peer"],data["notes"],bool(old["favorite"]) if old else False,did)
            refresh_devices()
        return record_form("Edit device" if edit else "New device",[
            ("company","Company",initial_company),
            ("name","Name",old["name"] if old else ""),
            ("peer","RustDesk ID",old["peer_id"] if old else ""),
            ("notes","Notes",old["notes"] if old else "")],save)
    def remove(tree, fn):
        key = selected(tree)
        if key is not None and messagebox.askyesno("DIAN",tr("Delete selected record?"),parent=root):
            fn(key); refresh()
    def current_device():
        return next((d for d in repo.devices() if d["id"] == selected(devices)),None)
    def toggle():
        d = current_device()
        if d:
            repo.save_device(d["company_id"],d["name"],d["peer_id"],d["notes"],not d["favorite"],d["id"])
            refresh_devices()
    guard = RequestGuard()
    requests = {}
    request_window = None
    request_refresh = None
    def show_requests():
        nonlocal request_window, request_refresh
        if request_window is not None and request_window.winfo_exists():
            request_refresh()
            request_window.lift()
            return
        win = tk.Toplevel(root)
        request_window = win
        win.title("درخواست‌های اتصال" if language == "fa" else "Connection requests")
        win.geometry("720x360")
        tabs = ttk.Notebook(win)
        tabs.pack(fill="both",expand=True,padx=10,pady=10)
        overview = ttk.Frame(tabs)
        tabs.add(overview,text="همه درخواست‌ها" if rtl else "All requests")
        tree = ttk.Treeview(overview,columns=("device","peer","mode","state"),show="headings")
        for key,label in (("device","Device"),("peer","Peer"),("mode","Type"),("state","State")):
            tree.heading(key,text=("نوع درخواست" if rtl else "Request type") if key == "mode" else tr(label))
        tree.pack(fill="both",expand=True,padx=10,pady=10)
        def reload():
            tree.delete(*tree.get_children())
            for tab in tabs.tabs()[1:]:
                widget = tabs.nametowidget(tab)
                tabs.forget(tab)
                widget.destroy()
            for request_key, (peer, item, mode) in requests.items():
                mode_label = {
                    "remote": "اتصال ریموت" if rtl else "Remote control",
                    "files": "انتقال فایل" if rtl else "File transfer",
                }[mode]
                state_label = "درخواست ارسال شد" if rtl else "Launch requested"
                tree.insert("", "end", iid=request_key, values=(item, peer, mode_label, state_label))
                page = ttk.Frame(tabs,padding=16)
                tabs.add(page,text=f"{item} · {mode_label}")
                ttk.Label(page,text=item).pack(pady=8)
                ttk.Label(page,text=peer).pack(pady=8)
                ttk.Label(page,text="وضعیت واقعی جلسه نامشخص است" if rtl else "Actual session status unknown").pack(pady=8)
                ttk.Button(page,text="حذف درخواست" if rtl else "Dismiss request",command=lambda key=request_key:(requests.pop(key,None),reload())).pack(pady=8)
        request_refresh = reload
        def dismiss():
            for request_key in tree.selection():
                requests.pop(request_key,None)
            reload()
        ttk.Button(win,text="حذف از فهرست (بدون قطع اتصال)" if language == "fa" else "Dismiss (does not disconnect)",command=dismiss).pack(pady=5)
        ttk.Button(win,text=tr("Refresh"),command=reload).pack(pady=5)
        reload()
    ttk.Button(tools_bar,text="درخواست‌های اتصال" if language == "fa" else "Connection requests",command=show_requests).pack(side="right")
    def track_request(device, mode):
        peer = device["peer_id"]
        requests[f"{mode}:{peer}"] = (peer, device["name"], mode)
        if request_window is not None and request_window.winfo_exists():
            request_refresh()

    def connect():
        d = current_device()
        if not d: return
        if f'remote:{d["peer_id"]}' in requests and not messagebox.askyesno("DIAN","درخواست مجدد ارسال شود؟" if language == "fa" else "Send another request for this device?",parent=root): return
        exe = Path(client.get())
        if not exe.is_file() or exe.suffix.lower() != ".exe":
            raise ValueError(tr("Select a trusted full RustDesk executable first."))
        if not messagebox.askyesno("DIAN",tr("Launch authorized connection using the selected client?"),parent=root): return
        exe = exe.resolve()
        try:
            if not guard.request(str(exe), d["peer_id"]):
                messagebox.showinfo("DIAN","درخواست تکراری متوقف شد." if language == "fa" else "Duplicate request suppressed.",parent=root)
                return
        except Exception:
            request_id = history.record(d["company_name"], d["name"], d["peer_id"], getpass.getuser())
            history.outcome(request_id, "LaunchFailed")
            raise
        request_id = history.record(d["company_name"], d["name"], d["peer_id"], getpass.getuser())
        history.outcome(request_id, "LaunchRequested")
        track_request(d, "remote")
        messagebox.showinfo("DIAN",tr("Launch requested. Session is not verified."),parent=root)
    def transfer_files():
        d = current_device()
        if not d:
            return
        if not messagebox.askyesno("DIAN","درخواست انتقال فایل ارسال شود؟" if rtl else "Request file transfer?",parent=root):
            return
        try:
            if not guard.request(client.get(),d["peer_id"],"files"):
                messagebox.showinfo("DIAN","درخواست تکراری متوقف شد." if rtl else "Duplicate request suppressed.",parent=root)
                return
        except Exception:
            request_id = history.record(d["company_name"],d["name"],d["peer_id"],getpass.getuser())
            history.note(request_id,"File transfer request")
            history.outcome(request_id,"LaunchFailed")
            raise
        request_id = history.record(d["company_name"],d["name"],d["peer_id"],getpass.getuser())
        history.note(request_id,"File transfer request")
        history.outcome(request_id,"LaunchRequested")
        track_request(d, "files")
        messagebox.showinfo("DIAN",tr("Launch requested. Session is not verified."),parent=root)
    ttk.Button(tools_bar,text="انتقال فایل" if rtl else "File transfer",command=lambda:safe(transfer_files)).pack(side="right")
    def manage_password():
        d = current_device()
        if not d:
            messagebox.showinfo("DIAN",tr("Select a device first."),parent=root)
            return
        win = tk.Toplevel(root)
        win.title(tr("Connection password"))
        win.transient(root)
        ttk.Label(win,text=d["name"],padding=12).pack()
        status = tk.StringVar()
        def refresh_status():
            status.set(tr("Encrypted password stored") if vault.has(d["id"]) else tr("Ask in RustDesk"))
        ttk.Label(win,textvariable=status,padding=8).pack()
        def save():
            password = simpledialog.askstring("DIAN",tr("New password"),show="*",parent=win)
            if password is not None:
                vault.save(d["id"],password)
                refresh_status()
        def reveal_password():
            if not vault.has(d["id"]):
                return
            if not messagebox.askyesno("DIAN","نمایش موقت رمز؟" if language == "fa" else "Reveal password temporarily?",parent=win):
                return
            secret = vault.retrieve(d["id"])
            dialog = tk.Toplevel(win)
            dialog.title(tr("Connection password"))
            dialog.transient(win)
            value = tk.StringVar(value=secret)
            ttk.Entry(dialog,textvariable=value,state="readonly",width=36).pack(padx=16,pady=16)
            def close():
                dialog.after_cancel(timer)
                value.set("")
                dialog.destroy()
            dialog.protocol("WM_DELETE_WINDOW",close)
            ttk.Button(dialog,text="بستن" if language == "fa" else "Close",command=close).pack(pady=8)
            timer = dialog.after(15000,close)
            dialog.grab_set()
        def remove_password():
            if messagebox.askyesno("DIAN",tr("Remove saved password?"),parent=win):
                vault.remove(d["id"])
                refresh_status()
        ttk.Button(win,text="نمایش موقت رمز" if language == "fa" else "Reveal temporarily",command=lambda:safe(reveal_password)).pack(fill="x",padx=12,pady=4)
        ttk.Button(win,text=tr("Save / replace password"),command=lambda:safe(save)).pack(fill="x",padx=12,pady=4)
        ttk.Button(win,text=tr("Ask in RustDesk (remove saved password)"),command=lambda:safe(remove_password)).pack(fill="x",padx=12,pady=4)
        ttk.Label(win,text=tr("Automatic password delivery is not enabled."),padding=12).pack()
        refresh_status()
    ttk.Button(tools_bar,text=tr("Password"),command=lambda:safe(manage_password)).pack(side="right")
    def show_history():
        win = tk.Toplevel(root)
        win.title(tr("Connection request history"))
        win.geometry("950x420")
        fields = ("requested_at","company","device","peer_id","operator","state","notes")
        tree = ttk.Treeview(win, columns=fields, show="headings", selectmode="browse")
        for field in fields:
            tree.heading(field,text=tr(field.replace("_"," ").title()))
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
            note = simpledialog.askstring(tr("History"),tr("Notes"),initialvalue=tree.item(str(key),"values")[-1],parent=win)
            if note is not None:
                history.note(key,note)
                reload()
        ttk.Button(win,text=tr("Edit note"),command=lambda:safe(edit_note)).pack(side="left")
        ttk.Button(win,text=tr("Refresh"),command=lambda:safe(reload)).pack(side="left")
        reload()
    ttk.Button(tools_bar,text=tr("History"),command=lambda:safe(show_history)).pack(side="right")
    actions = ttk.Frame(root,padding=8)
    actions.pack(fill="x")
    action_items = [("New company",company_edit),("Edit company",lambda:company_edit(True)),("Delete company",lambda:remove(companies,repo.delete_company)),("All devices",lambda:(companies.selection_remove(*companies.selection()),refresh_devices())),("New device",device_edit),("Edit device",lambda:device_edit(True)),("Delete device",lambda:remove(devices,repo.delete_device)),("Favorite",toggle),("Connect",connect)]
    for index,(title,fn) in enumerate(action_items):
        ttk.Button(actions,text=tr(title),command=lambda f=fn:safe(f)).grid(row=index//5,column=4-index%5 if rtl else index%5,sticky="ew",padx=3,pady=3)
    for column in range(5):
        actions.columnconfigure(column,weight=1)
    def connect_clicked_device(event):
        row = devices.identify_row(event.y)
        if not row or devices.identify_region(event.x, event.y) != "cell":
            return
        devices.selection_set(row)
        devices.focus(row)
        safe(connect)
        return "break"
    devices.bind("<Double-1>", connect_clicked_device)
    companies.bind("<<TreeviewSelect>>",refresh_devices)
    query.trace_add("write",refresh_devices)
    favorites.trace_add("write",refresh_devices)
    refresh()
    try:
        if smoke:
            root.update_idletasks()
            root.update()
            win, fields, submit = company_edit()
            fields["name"].set("Smoke company")
            submit()
            assert not win.winfo_exists(), "Company form did not close"
            win, fields, submit = device_edit()
            fields["name"].set("Smoke device")
            fields["peer"].set("123456789")
            submit()
            assert not win.winfo_exists(), "Device form did not close"
            rows = repo.devices("Smoke device")
            assert len(rows) == 1, "Device form did not persist record"
            devices.selection_set(str(rows[0]["id"]))
            win, fields, submit = device_edit(True)
            fields["name"].set("Smoke edited")
            submit()
            assert not win.winfo_exists(), "Edit form did not close"
            assert len(repo.devices("Smoke edited")) == 1
            edited = repo.devices("Smoke edited")[0]
            devices.selection_set(str(edited["id"]))
            toggle()
            assert repo.devices("Smoke edited")[0]["favorite"] == 1
            from unittest.mock import patch

            assert bundled.is_file() or not require_bundled_client, "Bundled full client missing"
            if require_bundled_client:
                assert Path(client.get()) == bundled, "Bundled client was not selected"
            if not bundled.is_file():
                smoke_client = folder / "test-client.exe"
                smoke_client.touch()
                client.set(str(smoke_client))
            selected_client = Path(client.get()).resolve()
            second_id = repo.save_device(edited["company_id"], "Second device", "987654321")
            refresh()
            devices.selection_set(str(edited["id"]))
            with (
                patch.object(messagebox, "askyesno", return_value=True),
                patch.object(messagebox, "showinfo"),
                patch("engine.subprocess.Popen") as launch_client,
            ):
                connect()
                transfer_files()
                devices.selection_set(str(second_id))
                connect()
            assert [call.args[0] for call in launch_client.call_args_list] == [
                [str(selected_client), "--connect", "123456789"],
                [str(selected_client), "--file-transfer", "123456789"],
                [str(selected_client), "--connect", "987654321"],
            ], "Expected a launch for each device and request type"
            assert [row["state"] for row in history.recent()] == ["LaunchRequested"] * 3
            show_requests()
            request_tabs = next(
                widget for widget in request_window.winfo_children()
                if isinstance(widget, ttk.Notebook)
            )
            assert len(request_tabs.tabs()) == 4, "Separate requests must appear for each device and mode"
            first_window = request_window
            show_requests()
            assert request_window is first_window
            request_window.destroy()
            root.destroy()
        else:
            root.mainloop()
    finally:
        vault.close()
        history.close()
        repo.close()

if __name__ == "__main__":
    import sys
    if "--smoke-test" in sys.argv:
        import tempfile
        with tempfile.TemporaryDirectory() as directory:
            main(
                smoke=True, data_dir=directory,
                require_bundled_client="--require-bundled-client" in sys.argv,
            )
    else:
        main()
