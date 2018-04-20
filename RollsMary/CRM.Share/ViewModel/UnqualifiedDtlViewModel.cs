using CRM.Share.Model;
using CRM.Share.Service;
using CRM.Share.ShareService;
using GalaSoft.MvvmLight.Command;
using RollsMary.Base.ViewModel;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.ObjectModel;
using System.ComponentModel;
using System.Linq;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Input;

namespace CRM.Share.ViewModel {

    public class UnqualifiedDtlViewModel : ViewModelBase {

        //Cleanup Action
        public override void Cleanup() {
            if (_UcAgentVM1 != null) {
                _UcAgentVM1.PropertyChanged -= _UcAgentVM1_PropertyChanged;
                _UcAgentVM1.Cleanup();
            }
            _UcAgentVM1 = null;

            if (_UcCompanyVM != null) {
                _UcCompanyVM.PropertyChanged -= _UcCompanyVM_PropertyChanged;
                _UcCompanyVM.Cleanup();
            }
            _UcCompanyVM = null;

            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UnqualifiedDtlViewModel>(TypeKey);
            /**************************************************************/
        }

        #region private properties

        private IShareRepository __repository;

        #endregion private properties

        #region constructor

        public UnqualifiedDtlViewModel(IShareRepository pRepository) {
            __repository = pRepository;
        }

        #endregion constructor

        #region option list

        private ObservableCollection<Option> _DepartmentLst;

        public ObservableCollection<Option> DepartmentLst {
            get { return this._DepartmentLst; }
            set {
                Set(() => DepartmentLst, ref _DepartmentLst, value);
            }
        }

        private ObservableCollection<Option> _UnqualifiedTypeLst;

        public ObservableCollection<Option> UnqualifiedTypeLst {
            get { return this._UnqualifiedTypeLst; }
            set {
                Set(() => UnqualifiedTypeLst, ref _UnqualifiedTypeLst, value);
            }
        }

        private ObservableCollection<Option> _UnqualifiedReasonLst;

        public ObservableCollection<Option> UnqualifiedReasonLst {
            get { return this._UnqualifiedReasonLst; }
            set {
                Set(() => UnqualifiedReasonLst, ref _UnqualifiedReasonLst, value);
                this.ReasonProvider = new Provider.UnqualifiedReasonSuggestionProvider(value?.Select(obj => new Option { Key = obj.Key, Title = obj.Title }).ToList());
            }
        }

        private Provider.UnqualifiedReasonSuggestionProvider _reasonProvider;
        public Provider.UnqualifiedReasonSuggestionProvider ReasonProvider {
            get { return this._reasonProvider; }
            set {
                Set(() => ReasonProvider, ref _reasonProvider, value);
            }
        }

        private ObservableCollection<Option> _UnqualifiedStatusLst;

        public ObservableCollection<Option> UnqualifiedStatusLst {
            get { return this._UnqualifiedStatusLst; }
            set {
                Set(() => UnqualifiedStatusLst, ref _UnqualifiedStatusLst, value);
            }
        }

        private Option __selectedDeptCd;

        public Option SelectedDeptCd {
            get { return this.__selectedDeptCd; }
            set {
                Set(() => SelectedDeptCd, ref __selectedDeptCd, value);
                if (UnqualifiedResultData != null) {
                    UnqualifiedResultData.wDeptCd = value != null ? value.Key : string.Empty;
                }
            }
        }

        private Option __selectedReason;

        public Option SelectedReason {
            get { return this.__selectedReason; }
            set {
                Set(() => SelectedReason, ref __selectedReason, value);
                if (UnqualifiedResultData != null) {
                    UnqualifiedResultData.wReason = value != null ? value.Key : string.Empty;
                }
            }
        }

        private Option __selectedServiceStrCounter;

        public Option SelectedServiceStrCounter {
            get {
                return __selectedServiceStrCounter;
            }
            set {
                Set(() => SelectedServiceStrCounter, ref __selectedServiceStrCounter, value);
                if (UnqualifiedResultData != null) {
                    UnqualifiedResultData.wCounterRid = value != null ? Int64.Parse(value.Key) : 0;
                    UnqualifiedResultData.wCompNo = SysInfo.mServiceCounter.Where(q => q.RowID == UnqualifiedResultData.wCounterRid).Select(q => q.wRollexCompNo).FirstOrDefault();
                }
            }
        }

        #endregion option list

        #region AutoComplete TextBinding
        private string __deptCdName;
        public string DeptCdName {
            get { return this.__deptCdName; }
            set {
                Set(() => DeptCdName, ref __deptCdName, value);
            }
        }
        private string __serviceStrCounterName;
        public string ServiceStrCounterName {
            get { return this.__serviceStrCounterName; }
            set {
                Set(() => ServiceStrCounterName, ref __serviceStrCounterName, value);
            }
        }
        private string __reasonName;
        public string ReasonName {
            get { return this.__reasonName; }
            set {
                Set(() => ReasonName, ref __reasonName, value);
            }
        }
        #endregion

        #region UC

        private RollsMary.Base.ViewModel.UserControls.UcAgentViewModel _UcAgentVM1;

        public RollsMary.Base.ViewModel.UserControls.UcAgentViewModel UcAgentVM1 {
            get {
                //Load when using control
                if (_UcAgentVM1 == null) {
                    _UcAgentVM1 = new RollsMary.Base.ViewModel.UserControls.UcAgentViewModel(this.FunctionCd);
                    _UcAgentVM1.VisAgentCodeText = Visibility.Collapsed;
                    //_UcAgentVM1.PropertyChanged += _UcAgentVM1_PropertyChanged;
                    _UcAgentVM1.IsPopup = false;
                    _UcAgentVM1.IsShowAgentRemark = false;
                }
                return _UcAgentVM1;
            }
        }

        private RollsMary.Base.ViewModel.UserControls.UcCompanyViewModel _UcCompanyVM;

        public RollsMary.Base.ViewModel.UserControls.UcCompanyViewModel UcCompanyVM {
            get {
                //Load when using control
                if (_UcCompanyVM == null) {
                    _UcCompanyVM = new RollsMary.Base.ViewModel.UserControls.UcCompanyViewModel();
                    _UcCompanyVM.IsShowAllLocation = _UcCompanyVM.IsShowCurrCode = _UcCompanyVM.IsShowAllCompany = _UcCompanyVM.IsShowLocation = false;
                    _UcCompanyVM.wCompanyText = Lang.txtCRMPlace;
                    _UcCompanyVM.PropertyChanged += _UcCompanyVM_PropertyChanged;
                }
                return _UcCompanyVM;
            }
        }

        #endregion UC

        #region data

        private GetUnqualifiedResult __UnqualifiedResultData = new GetUnqualifiedResult();

        public GetUnqualifiedResult UnqualifiedResultData {
            get { return __UnqualifiedResultData; }
            set {
                Set(() => UnqualifiedResultData, ref __UnqualifiedResultData, value);
            }
        }

        private ICommand _getReasonCommand;

        public ICommand GetReasonCommand {
            get {
                if (_getReasonCommand == null) {
                    _getReasonCommand = new RelayCommand<object>((param) => LoadUnqualifiedReason());
                }
                return _getReasonCommand;
            }
        }

        #endregion data

        #region override functions

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.CRM_UNQUALIFIEDDTL;
            ModuleTitle = "CRM_UNQUALIFIEDDTL";
            TitleName = Lang.typeCRM_UNQUALIFIEDDTL_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {
            //Set_CommandEnable(CommandLst.SearchCommand, false);
            //Set_CommandEnable(CommandLst.ResetCommand, true);
            //Set_CommandEnable(CommandLst.AddCommand, true);
            //Set_CommandEnable(CommandLst.DelCommand, false);
            //Set_CommandEnable(CommandLst.SaveCommand, true);

            //Default value
            UnqualifiedResultData.wDeptCd = LoginInfo.wDept;
            if (DepartmentLst != null && DepartmentLst.Count > 0 && UnqualifiedResultData.wDeptCd != null) {
                SelectedDeptCd = DepartmentLst.Where(obj => obj.Key == UnqualifiedResultData.wDeptCd).FirstOrDefault();
            }
            UcCompanyVM.wCompNo = 0;

            LoadDepartment();
            LoadUnqualifiedType();
            //LoadUnqualifiedReason();
            LoadUnqualifiedStatus();
            if (ParamIn.bActionType == ActionType.UPDATE) {
                LoadData(ParamIn.bRowID);
                LoadRelated(ParamIn.bData as GetUnqualifiedLstResult);
            } else {
                var result = ParamIn.bData as GetUnqualifiedResult;
                if (result != null) {
                    UcAgentVM1.wAgentCodeIn = result.wAgentCodeIn;
                    UnqualifiedResultData.wBookingRid = result.wBookingRid;
                    UnqualifiedResultData.wBookingType = result.wBookingType;
                }

                SetSelectedServiceCounter(LoginInfo.wServiceCounterRid);
                UcCompanyVM.wCompNo = LoginInfo.wCompNo;
                UnqualifiedResultData.wUnqualifiedStatus = "ACTIVE";
                UnqualifiedResultData.wStatus = 'A';
            }

            base.Preload();
        }

        public override bool Before_SaveCommand() {
            if (!ValidateAutoComplete()) return false;

            if (string.IsNullOrWhiteSpace(UnqualifiedResultData.wDeptCd)) {
                ShowMessage(DialogType.Caution, string.Format(string.Concat(Lang.msgDepartmentError)));
                return false;
            } else if (UnqualifiedResultData.wCompNo <= 0) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.txtCRMPlace)));
                return false;
            } else if (string.IsNullOrWhiteSpace(_UcAgentVM1.wAgentCodeIn)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.typeAGENT_Core)));
                return false;
            } else if (string.IsNullOrWhiteSpace(UnqualifiedResultData.wUnqualifiedType)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.global_txtTypeCode)));
                return false;
            } else if (string.IsNullOrWhiteSpace(UnqualifiedResultData.wReason)) {
                ShowMessage(DialogType.Caution, string.Format(string.Concat(Lang.msgReasonError)));
                return false;
            } else if (string.IsNullOrWhiteSpace(UnqualifiedResultData.wUnqualifiedStatus)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wStatus)));
                return false;
            }
            SetUnqualified();
            return base.Before_SaveCommand();
        }
        private bool ValidateAutoComplete() {
            //部門
            if (SelectedDeptCd == null) {
                if (!string.IsNullOrWhiteSpace(DeptCdName) && DepartmentLst != null && DepartmentLst.Count > 0) {
                    if (DepartmentLst.Where(obj => (obj.Key.Trim() + " - " + obj.Title.Trim()) == DeptCdName).ToList().Count == 0) {
                        DeptCdName = string.Empty;
                        ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.wDepartment)));
                        return false;
                    } else {
                        SelectedDeptCd = DepartmentLst.Where(obj => (obj.Key.Trim() + " - " + obj.Title.Trim()) == DeptCdName).FirstOrDefault();
                    }
                } else if (!string.IsNullOrWhiteSpace(DeptCdName) && (DepartmentLst == null || DepartmentLst.Count == 0)) {
                    DeptCdName = string.Empty;
                    ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.wDepartment)));
                    return false;
                }
            }
            //服務櫃檯
            if (SelectedServiceStrCounter == null) {
                Provider.ServiceCounterSuggestionProvider _serviceCounterLst = new Provider.ServiceCounterSuggestionProvider();
                if (!string.IsNullOrWhiteSpace(ServiceStrCounterName) && _serviceCounterLst.ServiceCounterLst != null) {
                    if (_serviceCounterLst.ServiceCounterLst.Where(obj => obj.Title == ServiceStrCounterName).ToList().Count == 0) {
                        ServiceStrCounterName = string.Empty;
                        ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.global_txtServiceCounter)));
                        return false;
                    } else {
                        SelectedServiceStrCounter = _serviceCounterLst.ServiceCounterLst.Where(dl => dl.Title == ServiceStrCounterName).FirstOrDefault();
                    }
                } else if (!string.IsNullOrWhiteSpace(ServiceStrCounterName) && (_serviceCounterLst.ServiceCounterLst == null)) {
                    ServiceStrCounterName = string.Empty;
                    ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.global_txtServiceCounter)));
                    return false;
                }
            }
            //原因
            if (SelectedReason == null) {
                if (!string.IsNullOrWhiteSpace(ReasonName) && UnqualifiedReasonLst != null && UnqualifiedReasonLst.Count > 0) {
                    if (UnqualifiedReasonLst.Where(obj => obj.Title == ReasonName).ToList().Count == 0) {
                        ReasonName = string.Empty;
                        ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.wReason)));
                        return false;
                    } else {
                        SelectedReason = UnqualifiedReasonLst.Where(dl => dl.Title == ReasonName).FirstOrDefault();
                    }
                } else if (!string.IsNullOrWhiteSpace(ReasonName) && (UnqualifiedReasonLst == null || UnqualifiedReasonLst.Count == 0)) {
                    ReasonName = string.Empty;
                    ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.wReason)));
                    return false;
                }
            }
            return true;
        }
        public override void Run_SaveCommand() {
            try {
                bool isNoError = SaveResults();
                if (isNoError) {
                    ParamIn.bData = UnqualifiedResultData;
                    Run_CloseCommand();
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Corp Event Agent Detail", ParamIn.bActionType.ToString(), ex.Message));
            } finally {
                IsBusy = false;
            }
            base.Run_SaveCommand();
        }

        #endregion override functions

        #region load data

        private async void LoadData(long pRowID) {
            IsBusy = true;
            try {
                GetUnqualifiedRt _rt = new GetUnqualifiedRt() {
                    pRowID = pRowID,
                    bIp = LoginInfo.wCurrentIp
                };
                GetUnqualifiedRp _u = await __repository.GetUnqualifiedAsync(_rt);
                if (_u.msg == "OK") {
                    if (_u != null) {
                        UnqualifiedResultData = _u.result;
                        UcAgentVM1.IncludeTerminate = "Y";
                        UcAgentVM1.wAgentCodeIn = UnqualifiedResultData.wAgentCodeIn;
                        UcAgentVM1.IncludeTerminate = string.Empty;
                        UcCompanyVM.wCompNo = UnqualifiedResultData.wCompNo;
                        if (DepartmentLst != null && DepartmentLst.Count > 0 && UnqualifiedResultData.wDeptCd != null) {
                            SelectedDeptCd = DepartmentLst.Where(obj => obj.Key == UnqualifiedResultData.wDeptCd).FirstOrDefault();
                        }
                        if (UnqualifiedReasonLst != null && UnqualifiedReasonLst.Count > 0 && UnqualifiedResultData.wReason != null) {
                            SelectedReason = UnqualifiedReasonLst.Where(obj => obj.Key == UnqualifiedResultData.wReason).FirstOrDefault();
                        }
                        SetSelectedServiceCounter(UnqualifiedResultData.wCounterRid);
                    } else {
                        if (UnqualifiedResultData != null)
                            UnqualifiedResultData = null;
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private void LoadDepartment() {
            //IsBusy = true;
            try {
                DepartmentLst = new ObservableCollection<Option>(RollsMary.Share.Global.OptionLst.DepartmentLst.OptionsForRealDept);
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                //IsBusy = false;
            }
        }

        private void LoadUnqualifiedType() {
            //IsBusy = true;
            try {
                ObservableCollection<Option> _unqualifiedTypeLst = new ObservableCollection<Option>();
                _unqualifiedTypeLst.Add(new Option { Title = string.Empty, Key = "" });
                if (SysInfo.mLookup != null && SysInfo.mCRMDBLookup.Count > 0) {
                    foreach (mCRMLookupModel result in SysInfo.mCRMDBLookup.Where(obj => obj.wType == "UNQUALIFIED_TYPE").ToList())
                        _unqualifiedTypeLst.Add(new Option { Title = result.wTitle, Key = result.wCode.ToString() });
                }
                UnqualifiedTypeLst = _unqualifiedTypeLst;
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                //IsBusy = false;
            }
        }

        private void LoadUnqualifiedReason() {
            //IsBusy = true;
            try {
                if (SelectedReason != null) SelectedReason = null;
                ObservableCollection<Option> _unqualifiedReasonLst = new ObservableCollection<Option>();
                _unqualifiedReasonLst.Add(new Option { Title = string.Empty, Key = "" });
                UnqualifiedReasonLst = _unqualifiedReasonLst;
                if (SysInfo.mLookup != null && SysInfo.mCRMDBLookup.Count > 0) {
                    foreach (mCRMLookupModel result in SysInfo.mCRMDBLookup.Where(obj => obj.wType == "UNQUALIFIED_REASON" && obj.wParentCode == UnqualifiedResultData.wUnqualifiedType).ToList())
                        _unqualifiedReasonLst.Add(new Option { Title = result.wTitle, Key = result.wCode.ToString() });
                }
                UnqualifiedReasonLst = _unqualifiedReasonLst;
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                //IsBusy = false;
            }
        }

        private void LoadUnqualifiedStatus() {
            //IsBusy = true;
            try {
                ObservableCollection<Option> _unqualifiedStatusLst = new ObservableCollection<Option>();
                _unqualifiedStatusLst.Add(new Option { Title = string.Empty, Key = "" });
                if (SysInfo.mLookup != null && SysInfo.mCRMDBLookup.Count > 0) {
                    foreach (mCRMLookupModel result in SysInfo.mCRMDBLookup.Where(obj => obj.wType == "UNQUALIFIED_STATUS").ToList())
                        _unqualifiedStatusLst.Add(new Option { Title = result.wTitle, Key = result.wCode.ToString() });
                }
                UnqualifiedStatusLst = _unqualifiedStatusLst;
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                //IsBusy = false;
            }
        }

        #endregion load data

        #region Private functions

        private bool SaveResults() {
            try {
                UnqualifiedResultData.wUpdBy = base.UpdateUserRid ?? 0;
                UnqualifiedResultData.wUpdDt = DateTime.UtcNow.AddHours(8);
                UnqualifiedResultData.wAgentCodeIn = _UcAgentVM1.wAgentCodeIn;

                if (ParamIn.bActionType == ActionType.INSERT) {
                    UnqualifiedResultData.wCrtBy = base.UpdateUserRid ?? 0;
                    UnqualifiedResultData.wCrtDt = DateTime.UtcNow.AddHours(8);
                }

                SetUnqualifiedRt _rt = new SetUnqualifiedRt();
                _rt.bMainCompNo = LoginInfo.wCompMainNo;
                _rt.bIp = LoginInfo.wCurrentIp;
                GetUnqualifiedResult[] _lst = new GetUnqualifiedResult[1];
                _lst[0] = UnqualifiedResultData;
                _rt.pLst = _lst;
                _rt.bActionType = Utils.ParseActionType(ParamIn.bActionType);
                SetUnqualifiedRp _rp = __repository.SetUnqualified(_rt);
                if (!_rp.msg.Equals("OK")) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Unqualified Details", ParamIn.bActionType.ToString(), _rp.msg));
                    return false;
                } else {
                    if (_rp != null && _rp.wLst.Count() > 0) {
                        UnqualifiedResultData.RowID = _rp.wLst.FirstOrDefault().RowID;

                        if (ParamIn.bActionType == ActionType.INSERT) {
                            if (ParamIn.bFunctionCd != ViewModelCode.CRM_UNQUALIFIEDDTL && ParamIn.bFunctionCd != ViewModelCode.CRM_UNQUALIFIEDLST) {
                                ParamOut = ParamIn;
                                ParamOut.bRefNo = "UNQUILIFED";
                                ParamOut.bRowID = UnqualifiedResultData.RowID;
                            }
                            LoadData(_rp.wLst.FirstOrDefault().RowID);
                        }
                    }
                    ShowMessage(DialogType.Information, Lang.Msg_SaveSuccess);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Unqualified Details", ParamIn.bActionType.ToString(), ex.Message));
                return false;
            }
            return true;
        }

        private void SetUnqualified() {
            if (UnqualifiedResultData == null) {
                UnqualifiedResultData = new GetUnqualifiedResult();
            }
            if (string.IsNullOrWhiteSpace(UnqualifiedResultData.wAgentCodeIn)) {
                UnqualifiedResultData.wAgentCodeIn = "";
            }
            if (string.IsNullOrWhiteSpace(UnqualifiedResultData.wDeptCd)) {
                UnqualifiedResultData.wDeptCd = "";
            }
            if (string.IsNullOrWhiteSpace(UnqualifiedResultData.wUnqualifiedType)) {
                UnqualifiedResultData.wUnqualifiedType = "";
            }
            if (string.IsNullOrWhiteSpace(UnqualifiedResultData.wReason)) {
                UnqualifiedResultData.wReason = "";
            }
            if (string.IsNullOrWhiteSpace(UnqualifiedResultData.wUnqualifiedStatus)) {
                UnqualifiedResultData.wUnqualifiedStatus = "";
            }
            if (string.IsNullOrWhiteSpace(UnqualifiedResultData.wDetails)) {
                UnqualifiedResultData.wDetails = "";
            }
            if (string.IsNullOrWhiteSpace(UnqualifiedResultData.wFollowUpDetails)) {
                UnqualifiedResultData.wFollowUpDetails = "";
            }
            if (UnqualifiedResultData.wStatus == default(char)) {
                UnqualifiedResultData.wStatus = 'A';
            }
        }

        private void _UcAgentVM1_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            UnqualifiedResultData.wAgentCodeIn = _UcAgentVM1.wAgentCodeIn;
        }

        private void _UcCompanyVM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            UnqualifiedResultData.wCompNo = _UcCompanyVM.wCompNo;
        }

        private void SetSelectedServiceCounter(Int64 pCounterRid) {
            var _q = SysInfo.mServiceCounter.Where(q => q.RowID == pCounterRid);
            if (_q.Any()) {
                SelectedServiceStrCounter = _q.Select(q => new Option() {
                    Title = q.wCode.Trim() + " - " + q.wName.Trim(),
                    Key = q.RowID.ToString()
                }).FirstOrDefault();
            }
        }
        #endregion Private functions

        #region Related Booking
        private UnqualifiedRelatedBookingModel __relatedBooking;
        public UnqualifiedRelatedBookingModel RelatedBooking {
            get { return __relatedBooking; }
            set {
                Set(() => RelatedBooking, ref __relatedBooking, value);
                this.RaisePropertyChanged("BookingRefNo");
            }
        }

        public string BookingRefNo => this.RelatedBooking?.RefNo;

        public void ShowRelatedBooking() {
            var refItem = this.RelatedBooking;
            if (refItem != null)
                this.ShowRelatedView(refItem.RefRowId, refItem.RefNo, refItem.RefType);
        }

        private void ShowRelatedView(long rowId, string refNo, string refType) {
            if (rowId > 0) {
                switch (refType?.ToLower()) {
                    //其他消費 RefNo like 'D%'
                    case "additionalexpenses":
                        this.TryShowRelatedView("CRM.Booking.dll", "CRM.Booking.View.AdditionalExpensesInfoDtlView", rowId);
                        break;
                    //機票預訂  RefNo like 'A%'
                    case "airticket":
                        this.TryShowRelatedView("CRM.Booking.dll", "CRM.Booking.View.BookingAirTicketDtlView", rowId);
                        break;
                    //流動登機  RefNo like 'C%'
                    case "chk_in_svc":
                        this.TryShowRelatedView("CRM.Booking.dll", "CRM.Booking.View.BookingCheckInDtlView", rowId);
                        break;
                    //船票訂務  RefNo like 'F%'
                    case "ferry":
                        this.TryShowRelatedView("CRM.Booking.dll", "CRM.Booking.View.BookingFerryDtlView", rowId);
                        break;
                    //直升機票預訂  RefNo like 'L%'
                    case "heli":
                        this.TryShowRelatedView("CRM.Booking.dll", "CRM.Booking.View.BookingHeliDtlView", rowId);
                        break;
                    //酒店預訂  RefNo like 'H%'
                    case "hotel":
                        this.TryShowRelatedView("CRM.Booking.dll", "CRM.Booking.View.HotelBookingDtlView", rowId);
                        break;
                    //警察開路預訂  RefNo like 'E%'
                    case "leading_service":
                        this.TryShowRelatedView("CRM.Booking.dll", "CRM.Booking.View.LeadingServiceDtlView", rowId);
                        break;
                    //機場貴賓服務  RefNo like 'U%'
                    case "pickup_service":
                        this.TryShowRelatedView("CRM.Booking.dll", "CRM.Booking.View.PickupServiceDtlView", rowId);
                        break;
                    //私人飛機預訂  RefNo like 'P%'
                    case "pp":
                        this.TryShowRelatedView("CRM.Booking.dll", "CRM.Booking.View.BookingPrivatePlaneDtlView", rowId);
                        break;
                    //餐廳預訂  RefNo like 'R'
                    case "restaurant":
                        this.TryShowRelatedView("CRM.Booking.dll", "CRM.Booking.View.BookingRestaurantDtlView", rowId);
                        break;
                    //表演門票預訂  RefNo like 'S%'
                    case "showticket":
                        this.TryShowRelatedView("CRM.Booking.dll", "CRM.Booking.View.BookingShowTicketInfoDtlView", rowId);
                        break;
                    //導遊預訂  RefNo like 'G%'
                    case "tour":
                        this.TryShowRelatedView("CRM.Booking.dll", "CRM.Booking.View.TourGuideDtlView", rowId);
                        break;
                    //旅遊套票  RefNo like 'K%'
                    case "travel_package":
                        this.TryShowRelatedView("CRM.Booking.dll", "CRM.Booking.View.BookingTravelPackageDtlView", rowId);
                        break;
                    //簽證  RefNo like 'V%'
                    case "visa":
                        this.TryShowRelatedView("CRM.Booking.dll", "CRM.Booking.View.BookingVisaApplicationDtlView", rowId);
                        break;
                    //投訴管理  RefNo  like 'CAS%'
                    case "complaint":
                        this.TryShowRelatedView("CRM.Other.dll", "CRM.Other.View.ComplaintDtlView", rowId);
                        break;
                    //房間預訂
                    case "ebookingroom":
                        this.TryShowRelatedView("CRM.Booking.dll", "CRM.Booking.View.RoomBookingDtlView", rowId);
                        break;
                    //酒店查詢
                    case "ehotelrequest":
                        this.TryShowRelatedView("CRM.Booking.dll", "CRM.Booking.View.HotelBookingRequestAssignView", rowId);
                        break;
                    default:
                        break;
                }
            }
        }

        private void TryShowRelatedView(string assemblyName, string className, long? rowId, string pageActionType = "UnqualifiedDtl") {
            if (rowId.HasValue && (rowId.Value == -1 || rowId.Value > 0)) {
                ModelBase _param = new ModelBase() { bActionType = ActionType.UPDATE, bFunctionCd = FunctionCd, bRowID = rowId.Value, bPageActionType = pageActionType };
                CreatePopup(assemblyName, className, "", _param, true, _param.bActionType);
            } else {
                ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
            }
        }

        private async void LoadRelated(GetUnqualifiedLstResult result) {
            this.RelatedBooking = null;
            if (result != null && result.wBookingRid > 0) {
                switch (result.wBookingType?.ToLower()) {
                    case "ebooking":
                        this.RelatedBooking = await this.LoadRelatedBooking(result.wBookingRid);
                        break;
                    case "ebookingroom":
                        this.RelatedBooking = await this.LoadRelatedBookingRoom(result.wBookingRid);
                        break;
                    case "ebookingadditionexpense":
                        //refItem = await this.LoadRelatedBookingAdditionExpense(log.wRelatedRid.Value);
                        break;
                    case "ehotelrequest":
                        this.RelatedBooking = await this.LoadRelatedHotelRequest(result.wBookingRid);
                        break;
                    default:
                        break;
                }
            }
        }

        private async Task<UnqualifiedRelatedBookingModel> LoadRelatedBooking(long refRowId) {
            var request = new GetBooking_ShareRt {
                pBookingRid = refRowId,
                bLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };
            var response = await Task.Factory.StartNew(() => this.__repository.GetBooking(request));
            if (response.msg == "OK") {
                var item = response.wLst?.FirstOrDefault();
                if (item != null) {
                    return new UnqualifiedRelatedBookingModel {
                        RefRowId = item.RowID,
                        RefNo = item.wRefNo,
                        RefType = item.wBookingType
                    };
                }
            }

            return null;
        }

        private async Task<UnqualifiedRelatedBookingModel> LoadRelatedBookingRoom(long refRowId) {
            var request = new GetRoomBookingRefNoForShareRt() {
                pBookingRoomRid = refRowId,
                bLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };
            var response = await Task.Factory.StartNew(() => this.__repository.GetRoomBookingRefNoForShare(request));
            if (response.msg == "OK") {
                var item = response.wLst?.FirstOrDefault();
                if (item != null) {
                    return new UnqualifiedRelatedBookingModel {
                        RefRowId = item.wBookingRoomRid,
                        RefNo = item.wRefNo,
                        RefType = "ebookingroom"
                    };
                }
            }

            return null;
        }

        private async Task<UnqualifiedRelatedBookingModel> LoadRelatedHotelRequest(long pHotelRequestRid) {
            var request = new GetHotelRequestNoForShareRt {
                pHotelRequestRid = pHotelRequestRid,
                bIp = LoginInfo.wCurrentIp
            };

            var response = await Task.Factory.StartNew(() => this.__repository.GetHotelRequestNoForShare(request));
            if (response.msg == "OK") {
                var item = response.wLst?.FirstOrDefault();
                if (item != null) {
                    return new UnqualifiedRelatedBookingModel {
                        RefRowId = item.wHotelRequestRid,
                        RefNo = item.wRequestNo,
                        RefType = "eHotelRequest"
                    };
                }
            }

            return null;
        }
        #endregion Related Booking
    }
}