using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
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
using System.Collections.ObjectModel;
using System.Data;
using System.Linq;
using System.Windows;
using System.Windows.Input;

namespace RollsMary.Master.ViewModel {
    public class ShiftUserDtlViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (UcDateShiftVM != null) {
                _UcDateShiftVM.PropertyChanged -= UcDateShiftVM_PropertyChanged;
                UcDateShiftVM.Cleanup();
            }
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<ShiftUserDtlViewModel>(TypeKey);
        }

        private MasterRepository _repository = new MasterRepository();
        private SearchPanelViewModel _spvm;
        private GetMUser_ByDeptResult __MUser;
        private string __Guid = "";
        private string __wRatio = "";

        public GetMUser_ByDeptResult MUser {
            get { return __MUser; }
            set { Set(() => MUser, ref __MUser, value); }
        }

        private SelectionList<GetMUser_ByDeptResult> __MUserList;
        private List<GetMUser_ByDeptResult> __MUserTempList;
        public SelectionList<GetMUser_ByDeptResult> MUserList {
            get { return __MUserList; }
            set {
                Set(() => MUserList, ref __MUserList, value);
            }
        }

        private GetShiftUser_RowIDResult __GetShiftUserResult;
        public GetShiftUser_RowIDResult GetShiftUserResult {

            get { return __GetShiftUserResult; }
            set {
                Set(() => GetShiftUserResult, ref __GetShiftUserResult, value);
            }
        }

        private ObservableCollection<GetOperateLocationGrpLstResult> _LocationGrpLst;
        public ObservableCollection<GetOperateLocationGrpLstResult> LocationGrpLst {
            get {
                return _LocationGrpLst;
            }
            set {
                Set(() => LocationGrpLst, ref _LocationGrpLst, value);
            }
        }

        private long __SelectedItem;
        public long SelectedItem {

            get { return __SelectedItem; }
            set {
                Set(() => SelectedItem, ref __SelectedItem, value);
                RaisePropertyChanged("SelectedItem");

            }
        }

        private string _wSearchText;
        public string wSearchText {
            get { return _wSearchText; }
            set {
                Set(() => wSearchText, ref _wSearchText, value);
            }
        }

        private string _wTitleName;
        public string wTitleName {
            get { return _wTitleName; }
            set {
                Set(() => wTitleName, ref _wTitleName, value);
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

        private decimal __wRateA;
        public decimal wRateA {

            get { return __wRateA; }
            set {
                Set(() => wRateA, ref __wRateA, value);
                RaisePropertyChanged("wRateA");

            }
        }

        private decimal __wRateB;
        public decimal wRateB {

            get { return __wRateB; }
            set {
                Set(() => wRateB, ref __wRateB, value);
                RaisePropertyChanged("wRateB");

            }
        }

        private Visibility _VisUcCompanyVM = Visibility.Collapsed;
        public Visibility VisUcCompanyVM {
            get {

                return _VisUcCompanyVM;
            }
            set { Set(() => VisUcCompanyVM, ref _VisUcCompanyVM, value); }
        }

        private Visibility _VisLocationGrp = Visibility.Collapsed;
        public Visibility VisLocationGrp {
            get {

                return _VisLocationGrp;
            }
            set { Set(() => VisLocationGrp, ref _VisLocationGrp, value); }
        }

        private Visibility _VisShareRate = Visibility.Collapsed;
        public Visibility VisShareRate {
            get {

                return _VisShareRate;
            }
            set { Set(() => VisShareRate, ref _VisShareRate, value); }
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

        private ICommand _CompSiteSelectionChangedCommand;
        public ICommand CompSiteSelectionChangedCommand {
            get {
                if (_CompSiteSelectionChangedCommand == null) {
                    _CompSiteSelectionChangedCommand = new RelayCommand<object>((param) => OnCompSiteSelectionChangedData(param));
                }
                return _CompSiteSelectionChangedCommand;
            }
        }

        private void OnGetAgentCommand(string pInputSearchText) {
            pInputSearchText = pInputSearchText ?? wSearchText;
            if (!string.IsNullOrEmpty(pInputSearchText)) {
                //MUserList = __MUserTempList.Where(q => q.wUsrIdCName.ToUpper().Contains(pInputSearchText.ToUpper())).ToList();
                MUserList = new SelectionList<GetMUser_ByDeptResult>(__MUserTempList.Where(q => q.wUsrIdCName.ToUpper().Contains(pInputSearchText.ToUpper())));
            } else {
                MUserList = new SelectionList<GetMUser_ByDeptResult>(__MUserTempList);
            }
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting

            FunctionCd = ViewModelCode.SHIFTUSERDTL;
            wTitleName = Lang.typeSHIFTUSERDTL_Core;
            SetDtlTitleName(wTitleName);
            //@@ModuleTitle = this.TitleName;

            base.Set_ViewModel();
        }

        public override void Preload() {

            if (ParamIn != null) {
                RowID = (ParamIn.bRowID);
                if (ParamIn.bData is SearchPanelViewModel) {
                    _spvm = (SearchPanelViewModel)ParamIn.bData;
                    Dept = _spvm.UcList1VM.SelectedValue;
                    DeptTitle = _spvm.UcList1VM.Title;

                }

                if (ParamIn.bFunctionCd == ViewModelCode.SHIFTUSERDTL) {
                    FunctionCd = ViewModelCode.SHIFTUSERDTL;
                    VisUcCompanyVM = Visibility.Visible;
                    VisLocationGrp = Visibility.Collapsed;
                    VisShareRate = Visibility.Collapsed;

                } else {
                    FunctionCd = ViewModelCode.OPERATESHIFTUSERDTL;
                    VisUcCompanyVM = Visibility.Collapsed;
                    VisLocationGrp = Visibility.Visible;
                    VisShareRate = PageActionType == ActionType.INSERT ? Visibility.Collapsed : Visibility.Visible;
                    wTitleName = Lang.typeOPERATESHIFTUSERDTL_Core;
                    SetDtlTitleName(wTitleName);
                    LoadLocationGrpLst();
                }

            }
            LoadMUser_ByDeptList();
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
                    _UcDateShiftVM.wShift = "4";
                    _UcDateShiftVM.PropertyChanged += UcDateShiftVM_PropertyChanged;
                }
                return _UcDateShiftVM;
            }
        }

        private void UcDateShiftVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (e.PropertyName == "wShift") {
                _UcDateTimePeriodVM.wFmDate = UcDateShiftVM.wDate;
                _UcDateTimePeriodVM.wToDate = UcDateShiftVM.wToDate;
                if (UcDateShiftVM.wShift == "4") {
                    _UcDateTimePeriodVM.wIsEnabled = true;
                    _UcDateTimePeriodVM.wFmDate = UcDateShiftVM.wDate;
                    _UcDateTimePeriodVM.wToDate = UcDateShiftVM.wToDate;
                } else {
                    //int _year, _month, _day;
                    //_year = ((DateTime)UcDateShiftVM.wDate).Year;
                    //_month = ((DateTime)UcDateShiftVM.wDate).Month;
                    //_day = ((DateTime)UcDateShiftVM.wDate).Day;
                    SetDateTimePeriod();
                    _UcDateTimePeriodVM.wIsEnabled = true;
                }
                RaisePropertyChanged("UcDateTimePeriodVM");
            } else if (e.PropertyName == "wToDate" || e.PropertyName == "wDate") {
                _UcDateTimePeriodVM.wFmDate = UcDateShiftVM.wDate;
                _UcDateTimePeriodVM.wToDate = UcDateShiftVM.wToDate;
            }
            _UcDateTimePeriodVM.IsShowDate = false;
            _UcDateTimePeriodVM.IsShowDateShift = false;
            RaisePropertyChanged("UcDateTimePeriodVM");
        }

        private void SetDateTimePeriod() {
            _UcDateTimePeriodVM = new UcDateTimePeriodViewModel();
            if (UcDateShiftVM.wShift == "1") {
                _UcDateTimePeriodVM.wFmDate = ((DateTime)UcDateShiftVM.wDate).Date;
                _UcDateTimePeriodVM.wFmTime = ((DateTime)UcDateShiftVM.wDate).Date.AddHours(8);
            } else if (UcDateShiftVM.wShift == "2") {
                _UcDateTimePeriodVM.wFmDate = ((DateTime)UcDateShiftVM.wDate).Date;
                _UcDateTimePeriodVM.wFmTime = ((DateTime)UcDateShiftVM.wDate).Date.AddHours(16);
            } else if (UcDateShiftVM.wShift == "3") {
                _UcDateTimePeriodVM.wFmDate = ((DateTime)UcDateShiftVM.wDate).Date.AddDays(1);
                _UcDateTimePeriodVM.wFmTime = ((DateTime)UcDateShiftVM.wDate).Date.AddDays(1);
            }
            if (UcCompanyVM.wLocation == "manila") {
                _UcDateTimePeriodVM.wFmDate = ((DateTime)_UcDateTimePeriodVM.wFmDate).AddHours(-2).Date;
                _UcDateTimePeriodVM.wFmTime = ((DateTime)_UcDateTimePeriodVM.wFmTime).AddHours(-2);
            }

            if (UcDateShiftVM.wShift == "1") {
                _UcDateTimePeriodVM.wToDate = ((DateTime)UcDateShiftVM.wToDate).Date;
                _UcDateTimePeriodVM.wToTime = ((DateTime)UcDateShiftVM.wToDate).Date.AddHours(16);
            } else if (UcDateShiftVM.wShift == "2") {
                if (UcCompanyVM.wLocation == "manila") {
                    _UcDateTimePeriodVM.wToDate = ((DateTime)UcDateShiftVM.wToDate).Date;
                    _UcDateTimePeriodVM.wToTime = ((DateTime)UcDateShiftVM.wToDate).Date.AddHours(22);
                } else {
                    _UcDateTimePeriodVM.wToDate = ((DateTime)UcDateShiftVM.wToDate).Date.AddDays(1);
                    _UcDateTimePeriodVM.wToTime = ((DateTime)UcDateShiftVM.wToDate).Date.AddDays(1);
                }
            } else if (UcDateShiftVM.wShift == "3") {
                _UcDateTimePeriodVM.wToDate = ((DateTime)UcDateShiftVM.wToDate).Date.AddDays(1);
                _UcDateTimePeriodVM.wToTime = ((DateTime)UcDateShiftVM.wToDate).Date.AddHours(8);
            }
            if (UcCompanyVM.wLocation == "manila" && UcDateShiftVM.wShift != "2") {
                _UcDateTimePeriodVM.wToDate = ((DateTime)_UcDateTimePeriodVM.wToDate).AddHours(-2).Date;
                _UcDateTimePeriodVM.wToTime = ((DateTime)_UcDateTimePeriodVM.wToTime).AddHours(-2);
            }
        }

        private UcDateTimePeriodViewModel _UcDateTimePeriodVM;

        public UcDateTimePeriodViewModel UcDateTimePeriodVM {
            get {
                if (_UcDateTimePeriodVM == null) {
                    _UcDateTimePeriodVM = new UcDateTimePeriodViewModel();
                    _UcDateTimePeriodVM.IsShowDateShift = false;
                    _UcDateTimePeriodVM.IsShowDate = false;
                    _UcDateTimePeriodVM.wFmDateTime = null;
                    _UcDateTimePeriodVM.wToDateTime = null;
                    _UcDateTimePeriodVM.wIsEnabled = true;
                }
                return _UcDateTimePeriodVM;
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
                    _UcCompanyVM.wLocation = LoginInfo.wLocation;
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
            if (MUserList.SelectedItems.Count() == 0) {
                ShowMessage(DialogType.Caution, Lang.global_msgMissData);
                return false;
            }
            if (FunctionCd == ViewModelCode.OPERATESHIFTUSERDTL && GetShiftUserResult == null) {
                ShowMessage(DialogType.Caution, Lang.statusPlsSelect + Lang.wLocationGrp);
                return false;
            }

            if (FunctionCd == ViewModelCode.OPERATESHIFTUSERDTL && (LocationGrpLst != null && GetShiftUserResult != null && LocationGrpLst.Where(r => r.RowID == GetShiftUserResult.wOperateLocationGrp && (r.wCode == "1" || r.wCode == "2")).Count() > 0) && (wRateA + wRateB) != MUserList.SelectedItems.Count()) {
                ShowMessage(DialogType.Caution, Lang.UserCountMustEqualToRate);
                return false;
            }

            if (FunctionCd == ViewModelCode.OPERATESHIFTUSERDTL && PageActionType == ActionType.EDIT && LocationGrpLst != null && GetShiftUserResult != null && LocationGrpLst.Where(r => r.RowID == GetShiftUserResult.wOperateLocationGrp && (r.wCode == "1" || r.wCode == "2")).Count() > 0) {
                ShowMessage(DialogType.Caution, Lang.txtLocationGrpInMacauCanNotEdit);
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
                SetDateTimePeriod();
                GetShiftUser_RowIDRp _u = await _repository.GetShiftUser_RowIDAsync(RowID);
                if (_u.msg == "OK" && _u.wLst != null) {
                    wUserRID = _u.wLst.wUserRID;
                    _UcCompanyVM.wCompNo = _u.wLst.wDutyCompNo;
                    _UcCompanyVM.wCageCodeIn = _u.wLst.wCageCodeIn;
                    _UcDateShiftVM.wDate = _u.wLst.wDate;
                    _UcDateShiftVM.wToDate = _u.wLst.wDate;
                    _UcDateShiftVM.wShift = _u.wLst.wShift.ToString();
                    _UcDateTimePeriodVM.wFmDate = _u.wLst.wStartDt;
                    _UcDateTimePeriodVM.wToDate = _u.wLst.wEndDt;
                    _UcDateTimePeriodVM.wFmTime = _u.wLst.wStartDt;
                    _UcDateTimePeriodVM.wToTime = _u.wLst.wEndDt;
                    if (_u.wLst.wStartDt != null)
                        _UcDateTimePeriodVM.wFmTimeText = ((DateTime)_u.wLst.wStartDt).ToString("HH:mm");
                    if (_u.wLst.wEndDt != null)
                        _UcDateTimePeriodVM.wToTimeText = ((DateTime)_u.wLst.wEndDt).ToString("HH:mm");
                    GetShiftUserResult = _u.wLst;
                    SelectedItem = _u.wLst.wUserRID;


                    if (FunctionCd == ViewModelCode.OPERATESHIFTUSERDTL && PageActionType == ActionType.EDIT && LocationGrpLst != null && GetShiftUserResult != null && LocationGrpLst.Where(r => r.RowID == GetShiftUserResult.wOperateLocationGrp && (r.wCode == "1" || r.wCode == "2")).Count() > 0) {
                        if (CheckCommand_Enable(CommandLst.SaveCommand)) {
                            Set_CommandEnable(CommandLst.SaveCommand, false);
                        }

                    }

                }
            } finally {
                IsBusy = false;
            }
        }

        private async void SaveData() {
            if (_UcDateShiftVM.wToDate == null) {
                _UcDateShiftVM.wToDate = _UcDateShiftVM.wDate;
            }

            //string _desc = string.Empty; // MutilComp.SelectedItems.Select(q => q.wCName).ToString();
            //foreach (var item in MUserList.SelectedItems) {
            //    if (!string.IsNullOrEmpty(_desc)) {
            //        _desc += ",";
            //    }
            //    _desc += item.wCName;
            //}
            __Guid = GenGuid();

            List<GetShiftUserLstResult> shiftUserLst = new List<GetShiftUserLstResult>();
            DateTime _loopDate = (DateTime)_UcDateShiftVM.wDate;
            DateTime? _loopEndDateTime = ((DateTime)_UcDateTimePeriodVM.wToTime);//Task #26556 營運跟單人新修改
            DateTime? _fmDateTime = _loopDate;
            DateTime? _toDateTime = _loopDate;
            _loopEndDateTime = (((DateTime)_loopEndDateTime).Date.AddHours(((DateTime)_UcDateTimePeriodVM.wToTime).Hour)).AddMinutes(((DateTime)_UcDateTimePeriodVM.wToTime).Minute);
            //_fmDateTime = (_loopDate.AddHours(((DateTime)_UcDateTimePeriodVM.wFmTime).Hour)).AddMinutes(((DateTime)_UcDateTimePeriodVM.wFmTime).Minute);
            //_toDateTime = (_loopDate.AddHours(((DateTime)_UcDateTimePeriodVM.wToTime).Hour)).AddMinutes(((DateTime)_UcDateTimePeriodVM.wToTime).Minute);
            _fmDateTime = (_loopDate.Add(((DateTime)_UcDateTimePeriodVM.wFmTime).Subtract(_loopDate)));
            _toDateTime = (_loopDate.Add(((DateTime)_UcDateTimePeriodVM.wToTime).Subtract(_loopDate)));
            if (_fmDateTime > _toDateTime)
                _toDateTime = ((DateTime)_toDateTime).AddDays(1);
            while (_fmDateTime <= _loopEndDateTime) {
                foreach (var item in MUserList.SelectedItems) {
                    shiftUserLst.Add(new GetShiftUserLstResult() {
                        RowID = RowID,
                        wCompNo = LoginInfo.wCompNo,
                        wCageCodeIn = LoginInfo.wCageCodeIn,
                        wLineGrp = LoginInfo.wLineGrp,
                        wDutyCompNo = _UcCompanyVM.wCompNo,
                        wDutyCageCodeIn = _UcCompanyVM.wCageCodeIn,
                        //wUserRID = MUser.RowID,
                        wUserRID = item.RowID,
                        wDate = _loopDate,
                        wShift = (_UcDateShiftVM.wShift ?? "").FirstOrDefault(),
                        wUpdDt = DateTime.UtcNow.AddHours(8),
                        wUpdBy = base.UpdateUserRid ?? 0,
                        wDeptCode = Dept,
                        wStartDt = _fmDateTime,
                        wEndDt = _toDateTime,
                        wGuid = __Guid,
                        wType = FunctionCd == ViewModelCode.SHIFTUSERDTL ? "PLACE" : "OPERATE",
                        wOperateLocationGrp = GetShiftUserResult == null ? null : GetShiftUserResult.wOperateLocationGrp
                    });
                }
                _fmDateTime = ((DateTime)_fmDateTime).AddDays(1);
                _toDateTime = ((DateTime)_toDateTime).AddDays(1);
                _loopDate = _loopDate.AddDays(1);
            }

            int _dataCount = (int)((DateTime)_UcDateShiftVM.wToDate - (DateTime)_UcDateShiftVM.wDate).TotalDays + 1;
            __wRatio = FunctionCd == ViewModelCode.SHIFTUSERDTL ? string.Empty : string.Format("{0}:{1}", Convert.ToInt32(wRateA), Convert.ToInt32(wRateB));

            SetShiftUserRt _rt = new SetShiftUserRt() {
                pShiftUserData = shiftUserLst.ToArray(),
                pRatio = __wRatio,
                pDateCount = _dataCount,
                bMainCompNo = LoginInfo.wCompMainNo,
                bActionType = PageActionType == ActionType.INSERT ? 'I' : 'U'
            };
            SetBaseRp _rtn = await _repository.SetShiftUser(_rt);
            if (_rtn.msg == "OK") {
                ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                Run_CloseCommand(PopupResultType.Success);
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rtn.msg);
            }
        }

        private async void DeleteData() {
            List<GetShiftUserLstResult> shiftUserLst = new List<GetShiftUserLstResult>();
            shiftUserLst.Add(new GetShiftUserLstResult() {
                RowID = RowID,
                wCompNo = LoginInfo.wCompNo,
                wCageCodeIn = LoginInfo.wCageCodeIn,
                wLineGrp = LoginInfo.wLineGrp,
                wDutyCompNo = _UcCompanyVM.wCompNo,
                wDutyCageCodeIn = _UcCompanyVM.wCageCodeIn,
                //wUserRID = MUser.RowID,
                wUserRID = wUserRID,
                wDate = (DateTime)_UcDateShiftVM.wDate,
                wShift = (_UcDateShiftVM.wShift ?? "").FirstOrDefault(),
                wUpdDt = DateTime.UtcNow.AddHours(8),
                wUpdBy = base.UpdateUserRid ?? 0
            });

            SetShiftUserRt _rt = new SetShiftUserRt() {
                pShiftUserData = shiftUserLst.ToArray(),
                bActionType = 'D'
            };
            SetBaseRp _rtn = await _repository.SetShiftUser(_rt);
            if (_rtn.msg == "OK") {
                ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                base.Run_CloseCommand(true);
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rtn.msg);
            }
        }
        private async void LoadMUser_ByDeptList() {
            IsBusy = true;
            try {
                GetMUser_ByDeptRp _u = await _repository.GetMUser_ByDept(new GetMUser_ByDeptRt() { pRoleCd = "", pDept = Dept, pStatus = "ACTIVE", pLineGrp = LoginInfo.wLineGrp });
                if (_u.msg == "OK") {
                    MUserList = new SelectionList<GetMUser_ByDeptResult>(_u.wLst);
                    __MUserTempList = _u.wLst.ToList();
                    LoadData();
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }
            } finally {
                IsBusy = false;
            }
        }
        #endregion



        public string GenGuid() {
            return string.Concat(DateTime.UtcNow.AddHours(8).ToString("yyyyMMddHHmmssfff"), "_", LoginInfo.wCompMainNo.ToString().PadRight(4, '0'), "_", "SHU");
        }

        private async void LoadLocationGrpLst() {

            GetOperateLocationGrpLstRt _getOperateLoacationGrpLst = new GetOperateLocationGrpLstRt() {
                pActive = 'Y',
                pType = "OPERATELOCATION",
                bPageNum = 0
            };

            GetOperateLocationGrpLstRp rp = await _repository.GetOperateLocationGrpLst(_getOperateLoacationGrpLst);

            if (rp.msg != "OK") {
                ShowMessage(DialogType.Error, rp.msg);
                return;
            } else {
                if (rp.wRecordCount > 0) {
                    LocationGrpLst = new ObservableCollection<GetOperateLocationGrpLstResult>(rp.wLst);
                } else {
                    if (LocationGrpLst != null) {
                        LocationGrpLst.Clear();
                    } else {
                        LocationGrpLst = new ObservableCollection<GetOperateLocationGrpLstResult>();
                    }
                }
                //LocationGrpLst.Insert(0, new GetOperateLocationGrpLstResult() { wCode = string.Empty, wHaveStaff = 0, wTitle = Lang.txtAddNewSite });
                if (GetShiftUserResult != null) {
                    //OperateTranDtl.wGameSite = LocationGrpLst.Select(s => s.wCode).FirstOrDefault();
                    RaisePropertyChanged("GetShiftUserResult");//有可能先load完OperateTranDtl
                }
            }
        }


        private void OnCompSiteSelectionChangedData(object param) {
            if (param != null && param is GetOperateLocationGrpLstResult) {
                GetOperateLocationGrpLstResult _result = param as GetOperateLocationGrpLstResult;
                if (GetShiftUserResult != null) {
                    GetShiftUserResult.wOperateLocationGrp = _result.RowID;
                } else {
                    GetShiftUserResult = new GetShiftUser_RowIDResult();
                    GetShiftUserResult.wOperateLocationGrp = _result.RowID;
                }

            }

            if (FunctionCd == ViewModelCode.OPERATESHIFTUSERDTL) {
                if (LocationGrpLst != null && GetShiftUserResult != null && LocationGrpLst.Where(r => r.RowID == GetShiftUserResult.wOperateLocationGrp && (r.wCode == "1" || r.wCode == "2")).Count() > 0) {
                    if (VisShareRate != Visibility.Visible) {
                        VisShareRate = Visibility.Visible;
                    }

                } else {
                    if (VisShareRate == Visibility.Visible) {
                        VisShareRate = Visibility.Collapsed;
                    }
                }
            }



        }

    }
}
