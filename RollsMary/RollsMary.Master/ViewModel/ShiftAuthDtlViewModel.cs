using GalaSoft.MvvmLight.Command;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Master.MasterService;
using RollsMary.Master.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Data;
using System.Linq;
using System.Windows;
using System.Windows.Input;


namespace RollsMary.Master.ViewModel {
    public class ShiftAuthDtlViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<ShiftAuthDtlViewModel>(TypeKey);
        }

        private MasterRepository _repository = new MasterRepository();
        private SearchPanelViewModel _spvm;
        private GetShiftAuthMUserResult __MUser;
        private string _oldSearchWord = "";

        public GetShiftAuthMUserResult MUser {
            get { return __MUser; }
            set { Set(() => MUser, ref __MUser, value); }
        }

        private List<GetShiftAuthMUserResult> __MUserList;
        private List<GetShiftAuthMUserResult> __MUserTempList;
        public List<GetShiftAuthMUserResult> MUserList {
            get { return __MUserList; }
            set {
                wUserRID = 0;
                Set(() => MUserList, ref __MUserList, value);
            }
        }

        private string _wSearchText;
        public string wSearchText {
            get { return _wSearchText; }
            set {
                Set(() => wSearchText, ref _wSearchText, value);
            }
        }

        private long _wUserRID;

        public long wUserRID {
            get { return _wUserRID; }
            set { Set(() => wUserRID, ref _wUserRID, value); }
        }

        private string __Dept;
        public string Dept {
            get { return __Dept; }
            set { Set(() => Dept, ref __Dept, value); }
        }

        private string __DeptTitle;
        public string DeptTitle {
            get { return __DeptTitle; }
            set { Set(() => DeptTitle, ref __DeptTitle, value); }
        }

        private ICommand _getAgentCommand;
        public ICommand GetAgentCommand {
            get {
                if (_getAgentCommand == null) {
                    _getAgentCommand = new RelayCommand<object>((param) => OnGetAgentCommand((param as string)));
                }
                return _getAgentCommand;
            }
        }

        private void OnGetAgentCommand(string pInputSearchText) {
            pInputSearchText = pInputSearchText ?? wSearchText;

            if (_oldSearchWord == pInputSearchText)
                return;

            if (!string.IsNullOrEmpty(pInputSearchText)) {
                _oldSearchWord = pInputSearchText;
                MUserList = __MUserTempList.Where(q => q.wUsrIdCName.ToUpper().Contains(pInputSearchText.ToUpper())).ToList();
            } else {
                MUserList = __MUserTempList;
            }
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.SHIFTAUTHDTL;
            SetDtlTitleName(Lang.txtRoleDtl);
            //@@ModuleTitle = this.TitleName;
            base.Set_ViewModel();
        }

        public override void Preload() {
            RowID = (ParamIn.bRowID);
            if (ParamIn != null) {
                if (ParamIn.bData is SearchPanelViewModel) {
                    _spvm = (SearchPanelViewModel)ParamIn.bData;
                    Dept = _spvm.UcList1VM.SelectedValue;
                    DeptTitle = _spvm.UcList1VM.Title;
                }
            }
            LoadShiftAuthMUserList();
            UcDateShiftVM.wIsToDateVisibile = (PageActionType == ActionType.INSERT) ? Visibility.Visible : Visibility.Collapsed;
            base.Preload();
        }

        public List<UcCompanyModel> CompanyResult {
            get {
                return Share.Global.SysInfo.UcCompany.ToList();
            }
        }

        private UcDateShiftViewModel _UcDateShiftVM;

        public UcDateShiftViewModel UcDateShiftVM {
            get {
                //Load when using control
                if (_UcDateShiftVM == null) {
                    _UcDateShiftVM = new UcDateShiftViewModel();
                    _UcDateShiftVM.ShiftItemSource = Share.Global.OptionLst.ShiftLst.Options_ALL;
                }
                return _UcDateShiftVM;
            }
        }

        private UcCompanyViewModel _UcCompanyVM;

        public UcCompanyViewModel UcCompanyVM {
            get {
                if (_UcCompanyVM == null) {
                    _UcCompanyVM = new UcCompanyViewModel();
                    _UcCompanyVM.IsShowCurrCode = false;
                    _UcCompanyVM.IsShowLocation = false;
                    _UcCompanyVM.IsShowAllCompany = false;
                    //_UcCompanyVM.wLocation = LoginInfo.wLocation;
                    _UcCompanyVM.wCompNo = LoginInfo.wCompNo;
                }
                return _UcCompanyVM;
            }
        }

        private long _RowID = 0;
        public long RowID {
            get { return _RowID; }
            set {
                Set(() => RowID, ref _RowID, value);
            }
        }

        //Command Function
        public override bool Before_SaveCommand() {
            //if (MUser == null) {
            if (wUserRID == 0) {
                ShowMessage(DialogType.Caution, Lang.global_msgMissData);
                return false;
            }
            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            SaveData();
            base.Run_SaveCommand();
        }

        public override void Run_DelCommand() {
            DeleteData();
            base.Run_DelCommand();
        }

        #region Function
        private async void LoadData() {
            IsBusy = true;
            try {
                _UcDateShiftVM.wDate = DateTime.Today.Date;
                _UcDateShiftVM.wToDate = DateTime.Today.Date;
                GetShiftAuth_RowIDRp _u = await _repository.GetShiftAuth_RowIDAsync(RowID);
                if (_u.msg == "OK") {
                    if (_u.wLst != null) {
                        /*
                        var _qExists = __MUserList.Where(q => q.wUsrId == _u.wLst.wAuthUsrId);
                        if (_qExists.Any()) {
                            __MUser = _qExists.FirstOrDefault();
                        }
                        _UcCompanyVM.wCompNo = _u.wLst.wCompNo;
                        */
                        wUserRID = _u.wLst.wUserRID;

                        _UcCompanyVM.wCageCodeIn = _u.wLst.wAuthCageCodeIn;
                        _UcCompanyVM.wCompNo = _u.wLst.wAuthCompNo;
                        _UcDateShiftVM.wDate = _u.wLst.wDate;
                        _UcDateShiftVM.wToDate = _u.wLst.wDate;
                        _UcDateShiftVM.wShift = _u.wLst.wShift.ToString();
                    } else {
                        Set_CommandEnable(CommandLst.DelCommand, false);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }
            } finally {
                IsBusy = false;
            }
        }

        private async void SaveData() {
            if (_UcDateShiftVM.wToDate == null) {
                _UcDateShiftVM.wToDate = _UcDateShiftVM.wDate;
            }

            List<GetShiftAuthListResult> shiftAuthLst = new List<GetShiftAuthListResult>();

            for (int i = 0; i < (int)((PageActionType == ActionType.INSERT ? (DateTime)_UcDateShiftVM.wToDate : (DateTime)_UcDateShiftVM.wDate) - (DateTime)_UcDateShiftVM.wDate).TotalDays + 1; i++) {
                shiftAuthLst.Add(new GetShiftAuthListResult() {
                    RowID = RowID,
                    wCompNo = LoginInfo.wCompNo,
                    wCageCodeIn = LoginInfo.wCageCodeIn,
                    wLineGrp = LoginInfo.wLineGrp,
                    wAuthCompNo = _UcCompanyVM.wCompNo,
                    wAuthCageCodeIn = _UcCompanyVM.wCageCodeIn,
                    //wUserRID = MUser.RowID,
                    wUserRID = wUserRID,
                    wDate = (DateTime)_UcDateShiftVM.wDate.Value.AddDays(i),
                    wShift = (_UcDateShiftVM.wShift ?? "").FirstOrDefault(),
                    wUpdDt = DateTime.UtcNow.AddHours(8),
                    wUpdBy = base.UpdateUserRid ?? 0
                });
            }

            int _dataCount = (int)((DateTime)_UcDateShiftVM.wToDate - (DateTime)_UcDateShiftVM.wDate).TotalDays + 1;

            SetShiftAuthRt _rt = new SetShiftAuthRt() {
                pShiftAuthData = shiftAuthLst.ToArray(),
                pDateCount = _dataCount,
                bMainCompNo = LoginInfo.wCompMainNo,
                bActionType = PageActionType == ActionType.INSERT ? 'I' : 'U'
            };
            SetBaseRp _rtn = await _repository.SetShiftAuth(_rt);
            if (_rtn.msg == "OK") {
                ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                Run_CloseCommand(PopupResultType.Success);
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rtn.msg);
            }
        }

        private async void DeleteData() {
            List<GetShiftAuthListResult> shiftAuthLst = new List<GetShiftAuthListResult>();
            shiftAuthLst.Add(new GetShiftAuthListResult() {
                RowID = RowID,
                wCompNo = LoginInfo.wCompNo,
                wCageCodeIn = LoginInfo.wCageCodeIn,
                wLineGrp = LoginInfo.wLineGrp,
                wAuthCompNo = _UcCompanyVM.wCompNo,
                wAuthCageCodeIn = _UcCompanyVM.wCageCodeIn,
                //wUserRID = MUser.RowID,
                wUserRID = wUserRID,
                wDate = (DateTime)_UcDateShiftVM.wDate,
                wShift = (_UcDateShiftVM.wShift ?? "").FirstOrDefault(),
                wUpdDt = DateTime.UtcNow.AddHours(8),
                wUpdBy = base.UpdateUserRid ?? 0
            });

            SetShiftAuthRt _rt = new SetShiftAuthRt() {
                pShiftAuthData = shiftAuthLst.ToArray(),
                bActionType = 'D'
            };
            SetBaseRp _rtn = await _repository.SetShiftAuth(_rt);
            if (_rtn.msg == "OK") {
                ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                base.Run_CloseCommand(true);
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rtn.msg);
            }
        }
        private async void LoadShiftAuthMUserList() {
            IsBusy = true;
            try {
                GetShiftAuthMUserRp _u = await _repository.GetShiftAuthMUser(new GetShiftAuthMUserRt() { pRoleCd = "", pDept = Dept, pStatus = "ACTIVE", pLineGrp = LoginInfo.wLineGrp });
                if (_u.msg == "OK") {
                    MUserList = new List<GetShiftAuthMUserResult>(_u.wLst);
                    __MUserTempList = MUserList;
                    LoadData();
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }
            } finally {
                IsBusy = false;
            }
        }
        #endregion
    }
}
