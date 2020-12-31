using GalaSoft.MvvmLight.Command;
using RollsMary.Base.ViewModel;
using RollsMary.Master.MasterService;
using RollsMary.Master.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows.Input;

namespace RollsMary.Master.ViewModel {
    public class AuthorSourceViewModel : ViewModelBase {

        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<AuthorSourceViewModel>(TypeKey);
        }

        #region properties

        private IMasterRepository __repository;
        private List<GetFunctionByRootResult> __functionLst;

        #endregion properties

        #region constructor

        public AuthorSourceViewModel() {
            __repository = new MasterRepository();
        }

        #endregion constructor

        #region getter and setter

        private ObservableCollection<MenuModel> _RootLst;
        public ObservableCollection<MenuModel> RootLst { get { return _RootLst; } set { Set(() => RootLst, ref _RootLst, value); } }

        private ObservableCollection<MenuModel> _MenuLst;
        public ObservableCollection<MenuModel> MenuLst { get { return _MenuLst; } set { Set(() => MenuLst, ref _MenuLst, value); } }

        private ObservableCollection<OrignModel> _OrignLst;
        public ObservableCollection<OrignModel> OrignLst { get { return _OrignLst; } set { Set(() => OrignLst, ref _OrignLst, value); } }

        #endregion getter and setter

        #region ICommand

        private ICommand _RootClick;
        public ICommand RootClick {
            get {
                return _RootClick ?? new RelayCommand<object>(OnRootClick);
            }
        }
        private ICommand _ItemAddCommand;
        public ICommand ItemAddCommand {
            get {
                return _ItemAddCommand ?? new RelayCommand<object>(OnItemAdd);
            }
        }
        private ICommand _ItemRemoveCommand;
        public ICommand ItemRemoveCommand {
            get {
                return _ItemRemoveCommand ?? new RelayCommand<object>(OnItemRemove);
            }
        }



        #endregion ICommand

        #region public functions

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.AUTHORSOURCE;
            this.TitleName = Lang.typeAUTHORSOURCE_Core;
        }

        public override void Preload() {
            LoadData();
            base.Preload();
        }

        public override void Run_SaveCommand() {
            SaveData();
            base.Run_SaveCommand();
        }

        #endregion public functions

        #region private functions

        private async void LoadData() {
            IsBusy = true;
            try {
                OnlyBaseRt _rt = new OnlyBaseRt() { bUsrId = LoginInfo.wUserId };
                GetFunctionByRootRp _rp = await __repository.GetFunctionByRoot(_rt);
                if (_rp.msg == "OK" && _rp.wRecordCount > 0) {
                    __functionLst = _rp.wLst.ToList();
                    RootLst = new ObservableCollection<MenuModel>();
                    foreach (var item in __functionLst.Where(e => e.wParentCd == "ROOT")) {
                        MenuModel _root = new MenuModel();
                        _root.wFunctionCd = item.wFunctionCd;
                        _root.wTitle = Lang.ResourceManager.GetString("type" + item.wFunctionCd + "_Core");
                        RootLst.Add(_root);
                    }
                    var _mlookup = SysInfo.mLookup.Where(e => e.wType == "KeyF2");
                    OrignLst = new ObservableCollection<OrignModel>();
                    foreach (var item in _mlookup) {
                        FormatOrign(item.wTitle, item.wCode);
                    }
                }
            } finally {
                IsBusy = false;
            }
        }

        private void FormatOrign(string _FuncStr, string _rowid) {
            if (_FuncStr != null) {
                string[] _strArray = _FuncStr.Split(new char[] { ',' }, StringSplitOptions.RemoveEmptyEntries);
                foreach (string Func in _strArray) {
                    if (!string.IsNullOrEmpty(Func)) {
                        OrignModel _orign = new OrignModel();
                        _orign.wFunctionCd = Func;
                        _orign.wTitle = Lang.ResourceManager.GetString("type" + Func + "_Core");
                        _orign.wCode = _rowid;
                        OrignLst.Add(_orign);
                    }
                }
            }
        }

        private void OnRootClick(object pData) {
            if (pData != null) {
                string _parentCd = pData as string;
                MenuLst = new ObservableCollection<MenuModel>();
                foreach (var item in __functionLst.Where(e => e.wParentCd == _parentCd)) {
                    MenuModel _menu = new MenuModel();
                    _menu.wFunctionCd = item.wFunctionCd;
                    _menu.wTitle = Lang.ResourceManager.GetString("type" + item.wFunctionCd + "_Core");
                    MenuLst.Add(_menu);
                }
            }
        }

        private void OnItemAdd(object pData) {
            if (pData != null) {
                MenuModel _menu = pData as MenuModel;
                if (OrignLst == null || !OrignLst.Where(e => e.wFunctionCd == _menu.wFunctionCd).Any()) {
                    OrignLst.Add(new OrignModel() { wFunctionCd = _menu.wFunctionCd, wTitle = _menu.wTitle });
                }
            }
        }

        private void OnItemRemove(object pData) {
            if (pData != null) {
                OrignModel _menu = pData as OrignModel;
                OrignLst.Remove(_menu);
            }
        }

        private async void SaveData() {
            List<mSysTableEx> _wLst = new List<mSysTableEx>();
            if (OrignLst != null) {
                int _rowCount = OrignLst.Where(e => e.wCode != null).Count();
                string[] _rowId = OrignLst.Where(e => e.wCode != null).Select(e => e.wCode).ToArray();
                string _wfuncStr = String.Join(",", OrignLst.Select(e => e.wFunctionCd).ToArray());
                bool _flag = true;
                int index = 0;
                while (_flag) {
                    mSysTableEx _mSys = new mSysTableEx();
                    _mSys.wType = "KeyF2";
                    _mSys.wCode = _rowCount > 0 && index < _rowCount ? _rowId[index] : null;
                    _mSys.wLocationGrp = LoginInfo.wCompLocationGrp;
                    _flag = _wfuncStr.Length > 3000;
                    _mSys.wValue = _wfuncStr.Substring(0, _flag ? 3000 : _wfuncStr.Length);
                    if (_flag)
                        _wfuncStr = _wfuncStr.Substring(0, 3000);
                    _wLst.Add(_mSys);
                }
                SysInfo.mLookup.Where(e => e.wType == "KeyF2").ToList().ForEach(e => SysInfo.mLookup.Remove(e));
                _wLst.ForEach(e => SysInfo.mLookup.Add(new RollsMary.Share.Models.mLookupModel() { wCode = e.wCode, wType = e.wType, wTitle = e.wValue }));
            } else {
                SysInfo.mLookup.Where(e => e.wType == "KeyF2").ToList().ForEach(e => SysInfo.mLookup.Remove(e));
            }
            SetAuthorSourceRt _rt = new SetAuthorSourceRt() {
                bMainCompNo = LoginInfo.wCompNo,
                wLst = _wLst.ToArray()
            };
            SetBaseRp _rp = await __repository.SetAuthorSource(_rt);
            if (_rp.msg == "OK") {
                ShowMessage(DialogType.Information, Lang.global_msgSuccess);
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rp.msg);
            }
        }


        #endregion private functions
    }

    public class MenuModel {
        public string wFunctionCd { get; set; }

        public string wTitle { get; set; }
    }

    public class OrignModel {
        public string wFunctionCd { get; set; }
        public string wCode { get; set; }
        public string wTitle { get; set; }
    }
}
