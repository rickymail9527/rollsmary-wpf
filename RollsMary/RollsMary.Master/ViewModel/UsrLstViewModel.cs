using System;
using System.Collections;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows.Controls;
using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Master.MasterService;
using RollsMary.Master.Model;
using RollsMary.Master.Service;
using RollsMary.Master.View;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Helpers.CardReader;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;

namespace RollsMary.Master.ViewModel {
    public class UsrLstViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (_UcPagerVM != null) {
                _UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
                _UcPagerVM.Cleanup();
            }
            _spvm.Cleanup();
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UsrLstViewModel>(TypeKey);
        }

        private const string PASS = "3CE4QF03-D8FK-E4FF-V63G-WJ2C0J8E6MC0";
        private const string SALT = "P2MC8N1B-E852-4F8I-4J68-C43E27C042E3";

        private MasterRepository _repository = new MasterRepository();
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.USRLST;
            TitleName = Lang.txtUsrLst;
            //@@ModuleTitle = this.TitleName;
            base.Set_ViewModel();
        }

        private string _roleCd;

        public override void Preload() {


            if (ParamIn != null)
            {
                if (ParamIn.bData != null)
                {
                    _roleCd = ParamIn.bData.ToString();
                    _spvm.UcRoleVM.wRoleCd = _roleCd;
                }

            }
                Run_Base_Command(CommandLst.SearchCommand);
                base.Preload(); 
        }

        private ObservableCollection<GetUsrListResult> _UserLstResult;

        public ObservableCollection<GetUsrListResult> UserLstResult {
            get { return _UserLstResult; }
            set { Set(() => UserLstResult, ref _UserLstResult, value); }
        }


        private ObservableCollection<GetUsrListResult> _UserLstExportResult;

        public ObservableCollection<GetUsrListResult> UserLstExportResult {
            get { return _UserLstExportResult; }
            set { Set(() => UserLstExportResult, ref _UserLstExportResult, value); }
        }


        //Search Panel Binding
        private SearchPanelViewModel _spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (_spvm == null) {
                    _spvm = new SearchPanelViewModel(this.FunctionCd);
                    _spvm.SearchPanelModel = new List<Base.Model.SearchPanelModel>();
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Text1, pSeq = 1, pText_Text = Lang.wUsrId, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Text2, pSeq = 2, pText_Text = Lang.global_txtLoginID, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    //Add what you want in Search panel
                    //   _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Company, pSeq = 1, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Role, pSeq = 3, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.UcList1, pSeq = 4, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pUcList_ItemList = Share.Global.OptionLst.DepartmentLst.OptionsAll, pUcList_ItemListName = Lang.global_txtDept, pUcList_ShowType = UcListShowType.ComboBox });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.UcList2, pSeq = 5, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pUcList_ItemList = Share.Global.OptionLst.UserStatusLst.Options, pUcList_ItemListName = Lang.global_txtStatus, pUcList_ShowType = UcListShowType.ComboBox });
                    //_spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.DateTimePeriod, pSeq = 4, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });

                }
                return _spvm;
            }
        }

        private UcPagerViewModel _UcPagerVM;

        public UcPagerViewModel UcPagerVM {
            get {
                if (_UcPagerVM == null) {
                    _UcPagerVM = new UcPagerViewModel();
                    _UcPagerVM.PropertyChanged += _UcPagerVM_PropertyChanged;
                }
                return _UcPagerVM;
            }
        }

        //Command Function
        public override void Run_AddCommand() {
            ModelBase _param = new EditUsrMessage() { RowId = -1, bActionType = ActionType.INSERT, pActionType = 'I' };
            CreatePageUsrDtl(_param);
            base.Run_AddCommand();
        }
        public override void Run_ResetCommand() {
            if (_spvm != null) {
                _spvm.Reset();
                _spvm.UcRoleVM.wRoleCd = string.Empty;
            }
            Run_Base_Command(CommandLst.SearchCommand);
            base.Run_ResetCommand();
        }

        public override bool Before_SearchCommand() {
            SearchStr = _spvm.GetSearchStr();

            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            SearchStr_Org = _spvm.GetSearchStr();
            //LoadData();
            _UcPagerVM.PageNum = 1;
            base.Run_SearchCommand();
        }

        


        public async override void Run_ListViewExportCommand(object pListView) {
            IsBusy = true;
            try
            {
                UserListRt _rt = new UserListRt()
                {
                    bSort = _UcPagerVM.SortParam,
                    bPageNum = 1,
                    bPageSize = int.MaxValue,
                    wRoleCd = (_spvm != null && _spvm.UcRoleVM != null) ? _spvm.UcRoleVM.wRoleCd : string.Empty,
                    wDept = _spvm.UcList1VM.SelectedItem.Key,
                    wSearchUsrId = _spvm.wText1,
                    wCName = _spvm.wText2,
                    wStatus = _spvm.UcList2VM.SelectedItem.Key,
                    wLineGrp = LoginInfo.wLineGrp
                };
                GetUserLstRp _u = await _repository.GetUserLst(_rt);

                if (_u.msg == "OK")
                {
                    if (_u.wRecordCount > 0)
                    {
                        Share.Helper.Report.ExportToExcel.ExportFromListView<GetUsrListResult>(pListView as ListView, _u.mLst);

                    }

                    else
                    {
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                }
                else
                {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }
            }
            finally
            {
                IsBusy = false;
            }
            base.Run_ListViewExportAllCommand(pListView);
           
        }


//Grid Command
private RelayCommand<object> __editGrid;
        public RelayCommand<object> editGrid {
            get {
                if (__editGrid == null) {
                    __editGrid = new RelayCommand<object>((param) => EditData(param));
                }
                return __editGrid;
            }
        }

        private RelayCommand __checkUserIDCommand;
        public RelayCommand CheckUserIDCommand {
            get { return __checkUserIDCommand ?? (__checkUserIDCommand = new RelayCommand(CheckStaffCardValid)); }
        }
        #region Function

        private async void LoadData() {
            IsBusy = true;
            try {
                UserListRt _rt = new UserListRt() { };
                _rt.bSort = _UcPagerVM.SortParam;
                _rt.bPageNum = _UcPagerVM.PageNum;
                _rt.bPageSize = _UcPagerVM.PageSize;
                _rt.wRoleCd = (_spvm != null && _spvm.UcRoleVM != null) ? _spvm.UcRoleVM.wRoleCd : string.Empty;
                _rt.wDept = _spvm.UcList1VM.SelectedItem.Key;
                _rt.wSearchUsrId = _spvm.wText1;
                _rt.wCName = _spvm.wText2;
                _rt.wStatus = _spvm.UcList2VM.SelectedItem.Key;
                _rt.wLineGrp = LoginInfo.wLineGrp;

                GetUserLstRp _u = await _repository.GetUserLst(_rt);
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        UserLstResult = new ObservableCollection<GetUsrListResult>(_u.mLst);
                        _UcPagerVM.RecordCount = UserLstResult.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                        if (_spvm != null) {
                            _spvm.ShowShortSearchPanel();
                        }
                    } else {
                        _UcPagerVM.RecordCount = 0;
                        if (UserLstResult != null) {
                            UserLstResult.Clear();
                        }

                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }
            } finally {
                IsBusy = false;
            }
        }
        /*
                private async void GetRoleLst() {
                    if (Share.Global.SysInfo.mRole != null && Share.Global.SysInfo.mRole.Count() > 0) {
                        return;
                    }
                    GetRoleRt _rt = new GetRoleRt() {
                        bMainCompNo = 10,bPageNum = _UcPagerVM.PageNum, bPageSize = _UcPagerVM.PageSize
                        //wLineGrp = "",
                        //wTitle = "",
                        //bSort = "DEFAULT",
                        //bPageNum = 0,
                        //bPageSize = 100
                    };
                    GetRoleLstRp _u = await _repository.GetRoleLst(_rt);

                    List<Share.Models.mRole> _convertList = new List<Share.Models.mRole>();

                    // _convertList.Add(new Share.Models.UcCompany() { wCompNo = 0, wCName = Share.Resources.Lang.typeCompAll, wLocation = "ALL", wSortSeq = 0 });
                    if (_u.wLst != null && _u.wLst.Count() > 0) {
                        _u.wLst.ToList().ForEach(e => _convertList.Add(e.CastWithPropertyNames<Share.Models.mRole>()));
                    }
                    Share.Global.SysInfo.mRole = _convertList;
                }
         * */
        private void EditData(object pRecord) {
            Check_ActionCodeProcess("EDIT", new EditUsrMessage() { RowId = ((GetUsrListResult)pRecord).RowID, pActionType = 'U', bActionType = ActionType.EDIT });
        }
        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            // Core View
            CreatePageUsrDtl(pParam);
        }

        private void CreatePageUsrDtl(ModelBase pParam) {

            CreatePage(typeof(UsrDtlView).Module.Name, typeof(UsrDtlView).FullName, "USRDTL", pParam, pParam.bActionType);

        }

        void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                case "SortParam":
                    if (SearchStr_Org != _spvm.GetSearchStr()) {
                        Run_Base_Command(CommandLst.SearchCommand);
                    } else {
                        LoadData();
                    }
                    break;
            }
        }

        //private void CheckUserID() {
        //    using (CardReader _c = new CardReader()) {
        //        long _DetectCardResult = 0;
        //        var _tmp = _c.DetectCard(null, false, true);

        //        _DetectCardResult = (long)_tmp;

        //        if (_DetectCardResult == 0) {
        //            string _rslt = "";
        //            string _errMsg = "";

        //            string _encryptData = _c.ReadStaffCard(CardReader.ENUM_CODE_TYPE.USER_ID, null, ref _errMsg, true);

        //            if (!string.IsNullOrEmpty(_encryptData)) {
        //                SymCryptography _symCrpt = new SymCryptography(SymCryptography.ServiceProviderEnum.AES);
        //                _symCrpt.Salt = SALT;
        //                _rslt = _symCrpt.Decrypt(_encryptData);
        //            }

        //            if (string.IsNullOrEmpty(_rslt)) {
        //                ShowMessage(DialogType.Caution, Lang.msgInfoCardReaderWriteFailed + " :" + _errMsg);
        //            }
        //            else {
        //                //SymCryptography _symCrpt = new SymCryptography(SymCryptography.ServiceProviderEnum.AES);
        //                //_symCrpt.Salt = SALT;
        //                ShowMessage(DialogType.Information, Lang.global_txtUserID + ": " + (_rslt));
        //            }
        //        }
        //        else {
        //            ShowMessage(DialogType.Caution, Lang.msgInfoNoSmartCardDetected);
        //        }
        //    }
        //}

        private async void CheckStaffCardValid() {
            string _cardActionCode = "";
            string _userID = "";

            try {
                using (CardReader _c = new CardReader()) {
                    long _detectCardResult = 0;
                    _detectCardResult = _c.DetectCard(null, false, true);

                    string _errMsg = "";
                    string _encryptData = "";

                    if (_detectCardResult == 0) {
                        _c.SetBuzzer(true);


                        _encryptData = _c.ReadStaffCard(CardReader.ENUM_CODE_TYPE.CARD_ACTION_CODE, null, ref _errMsg, true);

                        if (!string.IsNullOrEmpty(_encryptData)) {
                            //SymCryptography _symCrpt = new SymCryptography(SymCryptography.ServiceProviderEnum.AES);
                            //_symCrpt.Salt = Lang.wSaltStaffCard;
                            _cardActionCode = _encryptData;
                            //_cardActionCode = _symCrpt.Decrypt(_encryptData);
                        }
                    }

                    _encryptData = _c.ReadStaffCard(CardReader.ENUM_CODE_TYPE.USER_ID, null, ref _errMsg, true);

                    if (!string.IsNullOrEmpty(_encryptData)) {
                        SymCryptography _symCrpt = new SymCryptography(SymCryptography.ServiceProviderEnum.AES);
                        _symCrpt.Salt = SALT;
                        _userID = _symCrpt.Decrypt(_encryptData);
                    }

                    if (string.IsNullOrEmpty(_userID)) {
                        //ShowMessage(DialogType.Caution, Lang.msgInfoCardReaderWriteFailed + " :" + _errMsg);
                        return;
                    } else {
                        ShowMessage(DialogType.Information, Lang.global_txtUserID + ": " + (_userID));
                    }
                }

                if (_userID != "") {
                    int _month = 3;

                    if (SysInfo.mSysTable.Where(w => w.wItemCode == "STAFFCARD_CODE_EXPIRY_MTH").Any()) {
                        if (!int.TryParse(SysInfo.mSysTable.Where(w => w.wItemCode == "STAFFCARD_CODE_EXPIRY_MTH").Select(s => s.wValue).FirstOrDefault() ?? "", out _month))
                            _month = 3;
                    }

                    DateTime _createDateTime = new DateTime();
                    GetUserRp _getRp = await _repository.GetUser(new GetUserRt() { pLineGrp = "", pUsrID = _userID });

                    if (_getRp != null && _getRp.wLst != null && _getRp.wLst.Count() > 0) {
                        GetUsrResult _usr = _getRp.wLst.Where(w => w.wStatus == "ACTIVE").FirstOrDefault();

                        if (_usr != null) {
                            _createDateTime = _usr.wCardActCodeCrtDt ?? DateTime.MinValue;

                            if (_createDateTime.AddMonths(_month) < DateTime.UtcNow.AddHours(8)) {
                                ShowMessage(DialogType.Caution, Lang.txtStaff + Lang.global_txtCard + Lang.global_txtExpired);
                                return;
                            } else {
                                if (_usr.wStaffCardActionCode != _cardActionCode) {
                                    ShowMessage(DialogType.Caution, Lang.txtStaff + Lang.global_txtCard + Lang.global_txtInvalid);
                                    return;
                                } else
                                    ShowMessage(DialogType.Information, Lang.global_txtUserID + ": " + (_userID) + Lang.global_txtData + Lang.global_txtCorrect);
                            }
                        }
                    } else
                        ShowMessage(DialogType.Caution, Lang.txtStaff + Lang.txtNumber + Lang.global_txtInvalid);
                } else {
                    ShowMessage(DialogType.Caution, Lang.msgCardDateInvalid);

                    return;
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, _ex.Message);
                return;
            } finally {
            }

            return;
        }

        #endregion


    }
}
