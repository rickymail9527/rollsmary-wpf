using GalaSoft.MvvmLight.Command;
using RollsMary.Core.CoreService;
using RollsMary.Core.Service;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Windows;
using System.Windows.Input;

namespace RollsMary.Core.ViewModel {

    public class ChangeCompViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<ChangeCompViewModel>(TypeKey);
        }

        #region private properties

        private ICoreRepository __repository;

        #endregion private properties

        public ChangeCompViewModel() {
            __repository = new CoreRepository();
            VisEnableRegister = Visibility.Collapsed;
        }

        #region override

        public override void Set_ViewModel() {
            base.Set_ViewModel();
            FunctionCd = ViewModelCode.CHANGECOMP;
            ModuleTitle = Lang.btnChgComp;
            SetDtlTitleName(Lang.btnChgComp);
        }

        public override void Preload() {
            base.Preload();
            GetCompany_UserControl();
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            Login();
            base.px_ProcessAction(pFunctionCd, pActionType, pParam);
        }

        #endregion override

        #region ICommands

        private ICommand _CancelCommand;

        public ICommand CancelCommand {
            get {
                if (_CancelCommand == null) {
                    _CancelCommand = new RelayCommand(Run_CloseCommand);
                }
                return _CancelCommand;
            }
        }

        private ICommand _ConfirmCommand;

        public ICommand ConfirmCommand {
            get {
                if (_ConfirmCommand == null) {
                    _ConfirmCommand = new RelayCommand(OnConfirmCommand);
                }
                return _ConfirmCommand;
            }
        }

        private ICommand _EnableRegisterCommand;

        public ICommand EnableRegisterCommand {
            get {
                if (_EnableRegisterCommand == null) {
                    _EnableRegisterCommand = new RelayCommand(OnEnableRegisterCommand);
                }
                return _EnableRegisterCommand;
            }
        }

        private ICommand _RegisterCommand;

        public ICommand RegisterCommand {
            get {
                if (_RegisterCommand == null) {
                    _RegisterCommand = new RelayCommand(OnRegisterCommand);
                }
                return _RegisterCommand;
            }
        }

        #endregion ICommands

        #region properties

        public List<UcCompanyModel> _CompanyResult;

        public List<UcCompanyModel> CompanyResult {
            get {
                return _CompanyResult;
            }
            set { Set(() => CompanyResult, ref _CompanyResult, value); }
        }

        private UcCompanyModel _SelectedComp;

        public UcCompanyModel SelectedComp {
            get { return _SelectedComp; }
            set { Set(() => SelectedComp, ref _SelectedComp, value); }
        }

        public Visibility VisTelb { get; set; }

        private string _wEnableResister;

        public string wEnableResister {
            get { return _wEnableResister; }
            set { Set(() => wEnableResister, ref _wEnableResister, value); }
        }

        private Visibility _VisEnableRegister;

        public Visibility VisEnableRegister {
            get { return _VisEnableRegister; }
            set {
                Set(() => VisEnableRegister, ref _VisEnableRegister, value);
            }
        }

        #endregion properties

        #region functions

        private async void GetCompany_UserControl() {
            GetCompany_UserControlRp _u = await __repository.GetCompany_UserControlAsync();
            List<Share.Models.UcCompanyModel> _convertList = new List<Share.Models.UcCompanyModel>();
            if (_u.msg == "OK") {
                if (_u.wLst != null) {
                    _u.wLst.ToList().ForEach(e => _convertList.Add(e.CastWithPropertyNames<Share.Models.UcCompanyModel>()));
                }
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _u.msg);
            }

            CompanyResult = _convertList;
            SysInfo.UcCompany = _convertList;
            SelectedComp = _convertList.Where(q => /*q.wCageCName == LoginInfo.wCageCName &&*/ q.wCompNo == LoginInfo.wCompNo).FirstOrDefault();
            //RaisePropertyChanged("CompanyResult"));
        }

        private void OnConfirmCommand() {
            if (SelectedComp != null && SelectedComp.wCompNo != 0 && SelectedComp.wCageCodeIn != "") {
                Check_ActionCodeProcess(ActionType.EDIT.ToString(), null, FunctionCd);
            } else {
                ShowMessage(DialogType.Caution, string.Format("{0} : \r\n\r\n{1} \r\n{2} \r\n{3} \r\n{4}", Lang.msgInfoPlsInput, Lang.wComp, DbLang.wCageCode,
                                Lang.wDate, Lang.wShift));
            }
        }

        private void Login() {
            LoginInfo.wCompNo = SelectedComp.wCompNo;
            LoginInfo.wCageCodeIn = SelectedComp.wCageCodeIn;
            //改變了公司的號要改公司的名稱
            LoginInfo.wCompCName = SelectedComp.wCName;
            LoginInfo.wCompEName = SelectedComp.wEName;
            LoginInfo.wChipCodeAvailable = SelectedComp.wCurrCodeAvailable;
            if (LoginInfo.wCompMainNo == SelectedComp.wCompNo && LoginInfo.wMainCurrCode != "") {
                LoginInfo.wCurrCode = LoginInfo.wMainCurrCode;
            } else {
                LoginInfo.wCurrCode = SelectedComp.wCurrCode;
            }

            SetUserEnquiryLog(UserEnquiryType.USER, "Login");
            GetLoginInfo(LoginInfo.wCompMainNo, LoginInfo.wCageMainCodeIn, SelectedComp.wCompNo, SelectedComp.wCageCodeIn, LoginInfo.wLineGrp, DateTime.MinValue, null, LoginInfo.wUserRid ?? 0, true);
            if (LoginInfo.wLineGrp == "") {
                if (SysInfo.isTelbComp()) {
                    ParamIn.bData = Visibility.Visible;
                } else {
                    VisTelb = Visibility.Collapsed;
                    ParamIn.bData = Visibility.Collapsed;
                }
            }

            ParamOut = ParamIn;
            Run_CloseCommand(PopupResultType.Success);
        }

        private void GetLoginInfo(int pCompMainNo, string pCageMainCodeIn, int pCompNo, string pCageCodeIn,
          string pLineGrp, DateTime pAdj_Date, string pAdj_Shift, long pUsrRid, bool isLogined) {
            GetLoginInfoRt _rt = new GetLoginInfoRt() {
                wCompMainNo = pCompMainNo,
                wCageMainCodeIn = pCageMainCodeIn,
                wCompNo = pCompNo,
                wCageCodeIn = pCageCodeIn,
                wLineGrp = pLineGrp,
                wAdj_Date = null,
                wAdj_Shift = pAdj_Shift,
                wUsrRid = pUsrRid
            };
            GetLoginInfoRp _rtn = __repository.GetLoginInfo(_rt);
            if (_rtn.mLoginInfo != null) {
                LoginInfo.wCageCName = _rtn.mLoginInfo.wCageCName;
                LoginInfo.wCageCode = _rtn.mLoginInfo.wCageCode;
                LoginInfo.wCompCName = _rtn.mLoginInfo.wCompCName;
                LoginInfo.wCompNo = _rtn.mLoginInfo.wCompNo;
                LoginInfo.wCounter = _rtn.mLoginInfo.wCounter;
                LoginInfo.wCurrCode = _rtn.mLoginInfo.wCurrCode;
                LoginInfo.wCurrCName = _rtn.mLoginInfo.wCurrCName;
                LoginInfo.wLineGrp = _rtn.mLoginInfo.wUserLineGrp;
                LoginInfo.wLineGrpCompCName = _rtn.mLoginInfo.wLineGrpCompCName;
                LoginInfo.wLineGrpCompEName = _rtn.mLoginInfo.wLineGrpCompEName;
                LoginInfo.wLocation = _rtn.mLoginInfo.wLocation;
                LoginInfo.wLocationName = _rtn.mLoginInfo.wLocationName;
                LoginInfo.wUserRid = _rtn.mLoginInfo.wUserRid;
                LoginInfo.wInputShift = _rtn.mLoginInfo.wInputShift;
                LoginInfo.wInputDate = _rtn.mLoginInfo.wInputDate;
                LoginInfo.wYearMth = _rtn.mLoginInfo.wYearMth;
                LoginInfo.wCurrCodeAvailable = _rtn.mLoginInfo.wCurrCodeAvailable;
                LoginInfo.wChipCodeAvailable = _rtn.mLoginInfo.wChipCodeAvailable;
                LoginInfo.wPeriodCodeIn = _rtn.mLoginInfo.wPeriodCodeIn;
                LoginInfo.wCompLocationGrp = _rtn.mLoginInfo.wCompLocationGrp;
                LoginInfo.wPlaceDate = _rtn.mLoginInfo.wPlaceDate;
                LoginInfo.wPrinterRolling = _rtn.mLoginInfo.wPrinterRolling;
                LoginInfo.wPrinterChipB = _rtn.mLoginInfo.wPrinterChipB;
                LoginInfo.wPrinterChipI = _rtn.mLoginInfo.wPrinterChipI;
                LoginInfo.wPrinterExp = _rtn.mLoginInfo.wPrinterExp;
                LoginInfo.wPrinterIOU = _rtn.mLoginInfo.wPrinterIOU;
                LoginInfo.wPrinterReport = _rtn.mLoginInfo.wPrinterReport;
                LoginInfo.wPrintRow_Exp = _rtn.mLoginInfo.wPrintRow_Exp;
                LoginInfo.wPrintRow_Roll = _rtn.mLoginInfo.wPrintRow_Roll;
                LoginInfo.wDateStartTime = _rtn.mLoginInfo.wDateStartTime;
                LoginInfo.wDateEndTime = _rtn.mLoginInfo.wDateEndTime;
                LoginInfo.wExtLineGrp = _rtn.mLoginInfo.wExtLineGrp;
                LoginInfo.wNotForRolling = _rtn.mLoginInfo.wNotForRolling;
                LoginInfo.wRollVer = _rtn.mLoginInfo.wRollVer;
                LoginInfo.wTelbCompNoAvailable = _rtn.mLoginInfo.wTelbCompNoAvailable;
                LoginInfo.wDept = _rtn.mLoginInfo.wDept;
                LoginInfo.wIsOverseaLocation = _rtn.mLoginInfo.wIsOverseaLocation;
                LoginInfo.wCheckActionMode = _rtn.mLoginInfo.wCheckActionMode ?? '1';
                LoginInfo.wRoleCd = _rtn.mLoginInfo.wRoleCd;
                LoginInfo.wCompShortName = _rtn.mLoginInfo.wCompShortName;
                LoginInfo.wCageShortName = _rtn.mLoginInfo.wCageShortName;

                GetChipList();
                CoreSysInfoService _CoreSysInfoService = new CoreSysInfoService();
                _CoreSysInfoService.GetLookup();
                _CoreSysInfoService.GetLookUpLineGrp();
                _CoreSysInfoService.GetCompShift_ByCompNo();
                _CoreSysInfoService.GetCompany_UserControl();
                _CoreSysInfoService.GetLevelSet_UserControl();
                _CoreSysInfoService.GetCountry();
                _CoreSysInfoService.GetCountryCode();
                _CoreSysInfoService.GetRoleList_ByCompNo();
                _CoreSysInfoService.GetTranLogTable();
                _CoreSysInfoService.GetSysTableType();
                _CoreSysInfoService.GetRollCombo(pCompNo);
                _CoreSysInfoService.GetAllRollCombo();
                //_CoreSysInfoService.GetLineGrpUsr();
                _CoreSysInfoService.GetAddressList();
            }
        }

        private void OnEnableRegisterCommand() {
            if (!string.IsNullOrEmpty(LoginInfo.wAdminAccessCode) && wEnableResister == "#" + LoginInfo.wAdminAccessCode + "#") {
                VisEnableRegister = Visibility.Visible;
            }
        }

        private async void GetChipList() {
            GetChipListRp _rp = await __repository.GetChipList(new GetChipListRt() {
                pCompNo = LoginInfo.wCompNo,
                bPageSize = 999,
                bPageNum = 1
            });

            List<Share.Models.ChipModel> _lst = new List<Share.Models.ChipModel>();

            if (_rp != null && _rp.wLst != null) {
                _rp.wLst.ToList().ForEach(e => _lst.Add(e.CastWithPropertyNames<Share.Models.ChipModel>()));
            }

            SysInfo.ChipList = _lst;
        }

        private void OnRegisterCommand() {
        }

        #endregion functions
    }
}