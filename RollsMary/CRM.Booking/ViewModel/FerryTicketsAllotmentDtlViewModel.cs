using CRM.Booking.BookingService;
using CRM.Booking.Provider;
using CRM.Booking.Service;
using CRM.Booking.View;


using CRM.Share.ViewModel;
using RollsMary.Base.ViewModel;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Threading.Tasks;

namespace CRM.Booking.ViewModel {
    /// <summary>
    /// 
    /// </summary>
    public class FerryTicketsAllotmentDtlViewModel : ViewModelBase {
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (__ucUpdatedbyVM != null) {
                __ucUpdatedbyVM.PropertyChanged -= __ucUpdatedbyVM_PropertyChanged;
                __ucUpdatedbyVM.Cleanup();
            }
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<FerryTicketsAllotmentDtlViewModel>(TypeKey);
            /**************************************************************/
        }
        #region private properties
        private IBookingRepository __repository;
        private IBookingRepository bookingRepository = new BookingRepository();
        private GetAllotmentsofFerryRecordResult _oldAllotmentsofFerryRecordResultData;
        #endregion private properties

        private UcUpdatedbyViewModel __ucUpdatedbyVM;
        public UcUpdatedbyViewModel UcUpdatedbyVM {
            get {
                //Load when using control
                if (__ucUpdatedbyVM == null) {
                    __ucUpdatedbyVM = new UcUpdatedbyViewModel();
                    __ucUpdatedbyVM.PropertyChanged += __ucUpdatedbyVM_PropertyChanged;
                }
                return __ucUpdatedbyVM;
            }
        }

        private void __ucUpdatedbyVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcUpdatedbyViewModel" + "_" + e.PropertyName);
        }

        private FerryRouteSuggestionProvider __ferryRouteSuggestionProvider;
        public FerryRouteSuggestionProvider FerryRouteSuggestionProvider {
            get { return __ferryRouteSuggestionProvider ?? (__ferryRouteSuggestionProvider = new FerryRouteSuggestionProvider()); }
        }

        private bool __isAddMode;
        public bool IsAddMode {
            get { return this.__isAddMode; }
            set {
                Set(() => IsAddMode, ref __isAddMode, value);
            }
        }

        private string _isShowRefNo;
        public string isShowRefNo {
            get { return this._isShowRefNo; }
            set {
                Set(() => isShowRefNo, ref _isShowRefNo, value);
            }
        }

        private bool __showCancel;
        public bool ShowCancel {
            get { return this.__showCancel; }
            set {
                Set(() => ShowCancel, ref __showCancel, value);
            }
        }
        private bool __isEnable;
        public bool IsEnable {
            get { return __isEnable; }
            set {
                Set(() => IsEnable, ref __isEnable, value);
            }
        }
        private bool __isDetailEnable;
        public bool IsDetailEnable {
            get { return __isDetailEnable; }
            set {
                Set(() => IsDetailEnable, ref __isDetailEnable, value);
            }
        }

        private bool __isRemarkVisible;
        public bool IsRemarkVisible {
            get { return __isRemarkVisible; }
            set {
                Set(() => IsRemarkVisible, ref __isRemarkVisible, value);
            }
        }

        private string __wFirstAlphabetoftheTktAllotment;
        public string FirstAlphabetoftheTktAllotment {
            get { return this.__wFirstAlphabetoftheTktAllotment; }
            set {
                Set(() => FirstAlphabetoftheTktAllotment, ref __wFirstAlphabetoftheTktAllotment, value);
            }
        }

        private string __wReason;
        public string Reason {
            get { return this.__wReason; }
            set {
                Set(() => Reason, ref __wReason, value);
            }
        }
        private string __serviceCounterName;
        public string ServiceCounterName {
            get { return this.__serviceCounterName; }
            set {
                Set(() => ServiceCounterName, ref __serviceCounterName, value);
            }
        }
        private string __routeName;
        public string RouteName {
            get { return this.__routeName; }
            set {
                Set(() => RouteName, ref __routeName, value);
            }
        }

        private int __wFirstTicketNo;
        public int FirstTicketNo {
            get { return this.__wFirstTicketNo; }
            set {
                Set(() => FirstTicketNo, ref __wFirstTicketNo, value);
            }
        }

        private int __wLastTicketNo;
        public int LastTicketNo {
            get { return this.__wLastTicketNo; }
            set {
                Set(() => LastTicketNo, ref __wLastTicketNo, value);
            }
        }

        private ObservableCollection<Option> __ticketTypeLst;
        public ObservableCollection<Option> TicketTypeLst {
            get { return this.__ticketTypeLst; }
            set {
                Set(() => TicketTypeLst, ref __ticketTypeLst, value);
            }
        }

        private ObservableCollection<Option> __ferryClassLst;
        public ObservableCollection<Option> FerryClassLst {
            get { return this.__ferryClassLst; }
            set {
                Set(() => FerryClassLst, ref __ferryClassLst, value);
            }
        }

        private ObservableCollection<Option> __statusLst;
        public ObservableCollection<Option> StatusLst {
            get { return this.__statusLst; }
            set {
                Set(() => StatusLst, ref __statusLst, value);
            }
        }

        private ObservableCollection<Option> __currencyLst;
        public ObservableCollection<Option> CurrencyLst {
            get { return this.__currencyLst; }
            set {
                Set(() => CurrencyLst, ref __currencyLst, value);
            }
        }

        private ObservableCollection<Option> __routeLst;
        public ObservableCollection<Option> RouteLst {
            get { return this.__routeLst; }
            set {
                Set(() => RouteLst, ref __routeLst, value);
            }
        }

        private ObservableCollection<Option> __strCounterLst;
        public ObservableCollection<Option> StrCounterLst {
            get { return this.__strCounterLst; }
            set {
                Set(() => StrCounterLst, ref __strCounterLst, value);
            }
        }

        private GetAllotmentsofFerryRecordResult __AllotmentsofFerryRecordResultData;
        public GetAllotmentsofFerryRecordResult AllotmentsofFerryRecordResultData {
            get { return __AllotmentsofFerryRecordResultData; }
            set {
                Set(() => AllotmentsofFerryRecordResultData, ref __AllotmentsofFerryRecordResultData, value);
            }
        }

        private Option __selectedServiceCounter;
        public Option SelectedServiceCounter {
            get {
                return __selectedServiceCounter;
            }
            set {
                Set(() => SelectedServiceCounter, ref __selectedServiceCounter, value);
            }
        }
        private Option __selectedRoute;
        public Option SelectedRoute {
            get {
                return __selectedRoute;
            }
            set {
                Set(() => SelectedRoute, ref __selectedRoute, value);
                if (AllotmentsofFerryRecordResultData != null) {
                    if (value != null) { AllotmentsofFerryRecordResultData.wRouteRid = Convert.ToInt64(value.Key); }
                }
            }
        }
        public FerryTicketsAllotmentDtlViewModel(IBookingRepository pRepository) {
            __repository = pRepository;
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.ALLOTMENTOFFERRYRECORDDTL;
            ModuleTitle = "ALLOTMENTOFFERRYRECORDDTL";
            TitleName = Lang.typeALLOTMENTOFFERRYRECORDDTL_Core;
            base.Set_ViewModel();
        }

        public async override void Preload() {
            await Task.Factory.StartNew(() => this.FerryRouteSuggestionProvider.LoadData());

            Set_CommandEnable(CommandLst.SearchCommand, false);
            //Set_CommandEnable(CommandLst.ResetCommand, true);
            Set_CommandEnable(CommandLst.AddCommand, false);
            Set_CommandEnable(CommandLst.DelCommand, false);
            //Set_CommandEnable(CommandLst.SaveCommand, true);
            _oldAllotmentsofFerryRecordResultData = new GetAllotmentsofFerryRecordResult();
            AllotmentsofFerryRecordResultData = new GetAllotmentsofFerryRecordResult();
            ShowCancel = false;
            IsEnable = true;
            IsDetailEnable = true;
            isShowRefNo = "Collapsed";
            LoadData();
            AllotmentsofFerryRecordResultData.wAllotmentStatusCode = "N";
            AllotmentsofFerryRecordResultData.wStatus = 'A';
            AllotmentsofFerryRecordResultData.wCounterCName = SysInfo.mServiceCounter.Where(obj => obj.RowID == LoginInfo.wServiceCounterRid).Select(obj => obj.wName).FirstOrDefault();
            AllotmentsofFerryRecordResultData.wCurrCode = SysInfo.mServiceCounter.Where(x => x.RowID == LoginInfo.wServiceCounterRid).Select(y => y.wCurrCode).FirstOrDefault(); ;
            if (AllotmentsofFerryRecordResultData.wCurrCode == null) {
                AllotmentsofFerryRecordResultData.wCurrCode = "HKD";
            }
            AllotmentsofFerryRecordResultData.wValidDate = DateTime.Now;
            _oldAllotmentsofFerryRecordResultData.wAllotmentStatusCode = AllotmentsofFerryRecordResultData.wAllotmentStatusCode;
            _oldAllotmentsofFerryRecordResultData.wStatus = AllotmentsofFerryRecordResultData.wStatus;
            _oldAllotmentsofFerryRecordResultData.wCounterCName = AllotmentsofFerryRecordResultData.wCounterCName;
            _oldAllotmentsofFerryRecordResultData.wCurrCode = AllotmentsofFerryRecordResultData.wCurrCode;
            string _serviceCounterId = LoginInfo.wServiceCounterRid.ToString();
            if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                _oldAllotmentsofFerryRecordResultData = (GetAllotmentsofFerryRecordResult)RollsMary.Share.Utils.CloneObject(ParamIn.bData);
                IsAddMode = false;
                IsRemarkVisible = false;
                GetAllotmentsofFerryRecordResult _ParamInData = (ParamIn.bData as GetAllotmentsofFerryRecordResult);
                AllotmentsofFerryRecordResultData.RowID = _ParamInData.RowID;
                AllotmentsofFerryRecordResultData.wRoute = _ParamInData.wRoute;
                AllotmentsofFerryRecordResultData.wCounterCName = _ParamInData.wCounterCName;
                AllotmentsofFerryRecordResultData.wTicketTypeCode = _ParamInData.wTicketTypeCode;
                AllotmentsofFerryRecordResultData.wFerryClassCode = _ParamInData.wFerryClassCode;
                AllotmentsofFerryRecordResultData.wValidDate = _ParamInData.wValidDate.Equals(DateTime.MinValue) ? null : _ParamInData.wValidDate;
                AllotmentsofFerryRecordResultData.wAmount = _ParamInData.wAmount;
                AllotmentsofFerryRecordResultData.wAllotmentStatusCode = _ParamInData.wAllotmentStatusCode;
                AllotmentsofFerryRecordResultData.wAllotmentTicketNo = _ParamInData.wAllotmentTicketNo;
                AllotmentsofFerryRecordResultData.wCrtBy = _ParamInData.wCrtBy;
                AllotmentsofFerryRecordResultData.wCurrCode = _ParamInData.wCurrCode;
                AllotmentsofFerryRecordResultData.wRemark = _ParamInData.wRemark;
                AllotmentsofFerryRecordResultData.wStatus = _ParamInData.wStatus;
                AllotmentsofFerryRecordResultData.wRefNo = _ParamInData.wRefNo;
                _serviceCounterId = SysInfo.mServiceCounter.Where(q => q.wName == _ParamInData.wCounterCName).Select(q => q.RowID).FirstOrDefault().ToString();
                isShowRefNo = _ParamInData.wAllotmentStatusCode == "I" ? "Visible" : "Collapsed";
                UcUpdatedbyVM.wUpdByCName = _ParamInData.wUpdByCName;
                UcUpdatedbyVM.wUpdDt = _ParamInData.wUpdDt;
                UcUpdatedbyVM.wCreateDate = _ParamInData.wCrtDt;
                UcUpdatedbyVM.wCreatedByCName = _ParamInData.wCreatedByCName;
                UcUpdatedbyVM.IsShow = true;
                IsEnable = false;
                if (RouteLst != null && RouteLst.Count > 0 && AllotmentsofFerryRecordResultData.wRouteRid.ToString() != null) {
                    SelectedRoute = RouteLst.Where(obj => obj.Key == AllotmentsofFerryRecordResultData.wRouteRid.ToString()).FirstOrDefault();
                }
            } else {
                IsAddMode = true;
                IsRemarkVisible = true;
            }
            if (StrCounterLst != null && StrCounterLst.Count > 0 && !string.IsNullOrEmpty(_serviceCounterId)) {
                SelectedServiceCounter = StrCounterLst.Where(obj => obj.Key == _serviceCounterId).FirstOrDefault();
            }
            Set_CommandEnable(CommandLst.DelCommand, this.CanDelete &&
                (string.Equals(AllotmentsofFerryRecordResultData.wAllotmentStatusCode.ToString(), "N", StringComparison.OrdinalIgnoreCase)));
            if (AllotmentsofFerryRecordResultData.wAllotmentStatusCode == "C") {
                IsDetailEnable = false;
            }
            IsInitState = false;
            base.Preload();
        }

        #region Command

        #region ResetCommand
        public override void Run_ResetCommand() {
            AllotmentsofFerryRecordResultData = new GetAllotmentsofFerryRecordResult();
            base.Run_ResetCommand();
        }
        #endregion

        #region SaveCommand
        public override bool Before_SaveCommand() {
            if (!ValidateAutoComplete()) return false;

            if (IsAddMode) {
                if (string.IsNullOrEmpty(AllotmentsofFerryRecordResultData.wCounterCName) || AllotmentsofFerryRecordResultData.wCounterCName.Trim() == "") {
                    ShowMessage(DialogType.Caution, string.Format(string.Concat(Lang.wAllotmentsofFerryRecord, " " + Lang.msgServiceCounterError)));
                    return false;
                } else if (string.IsNullOrEmpty(AllotmentsofFerryRecordResultData.wTicketTypeCode) || AllotmentsofFerryRecordResultData.wTicketTypeCode.Trim() == "") {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wAllotmentsofFerryRecord, " " + Lang.txtFerryTicketType)));
                    return false;
                } else if (string.IsNullOrEmpty(AllotmentsofFerryRecordResultData.wFerryClassCode) || AllotmentsofFerryRecordResultData.wFerryClassCode.Trim() == "") {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wAllotmentsofFerryRecord, " " + Lang.wFerryClass)));
                    return false;
                } else if (string.IsNullOrEmpty(AllotmentsofFerryRecordResultData.wCurrCode) || AllotmentsofFerryRecordResultData.wCurrCode.Trim() == "") {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wAllotmentsofFerryRecord, " " + Lang.wCurrency)));
                    return false;
                } else if (FirstTicketNo <= 0) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wAllotmentsofFerryRecord, " " + Lang.wFirstTicketNo)));
                    return false;
                } else if (LastTicketNo <= 0) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wAllotmentsofFerryRecord, " " + Lang.wLastTicketNo)));
                    return false;
                } else if (FirstTicketNo >= LastTicketNo) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInvalidInputData, string.Concat(Lang.wAllotmentsofFerryRecord, " " + Lang.wLastTicketNo)));
                    return false;
                } else if (AllotmentsofFerryRecordResultData.wAllotmentStatusCode == null) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wAllotmentsofFerryRecord, " " + Lang.wStatus)));
                    return false;
                }
            }
            return base.Before_SaveCommand();
        }
        private bool ValidateAutoComplete() {
            //場館
            if (SelectedServiceCounter == null) {
                if (!string.IsNullOrWhiteSpace(ServiceCounterName) && StrCounterLst != null && StrCounterLst.Count > 0) {
                    if (StrCounterLst.Where(obj => obj.Title == ServiceCounterName).ToList().Count == 0) {
                        ServiceCounterName = string.Empty;
                        ShowMessage(DialogType.Warning, Lang.msgServiceCounterError);
                        return false;
                    } else {
                        SelectedServiceCounter = StrCounterLst.Where(dl => dl.Title == ServiceCounterName).FirstOrDefault();
                    }
                } else if (!string.IsNullOrWhiteSpace(ServiceCounterName) && (StrCounterLst == null || StrCounterLst.Count == 0)) {
                    ServiceCounterName = string.Empty;
                    ShowMessage(DialogType.Warning, Lang.msgServiceCounterError);
                    return false;
                }
            }
            //航線
            if (SelectedRoute == null) {
                if (!string.IsNullOrWhiteSpace(RouteName) && RouteLst != null && RouteLst.Count > 0) {
                    if (RouteLst.Where(obj => obj.Title == RouteName).ToList().Count == 0) {
                        RouteName = string.Empty;
                        ShowMessage(DialogType.Warning, Lang.msgRouteError);
                        return false;
                    } else {
                        SelectedRoute = RouteLst.Where(dl => dl.Title == RouteName).FirstOrDefault();
                    }
                } else if (!string.IsNullOrWhiteSpace(RouteName) && (RouteLst == null || RouteLst.Count == 0)) {
                    RouteName = string.Empty;
                    ShowMessage(DialogType.Warning, Lang.msgRouteError);
                    return false;
                }
            }
            return true;
        }
        public override void Run_SaveCommand() {
            try {
                List<SetAllotmentsofFerryRecordResult> list = new List<SetAllotmentsofFerryRecordResult>();

                for (int i = FirstTicketNo; i <= LastTicketNo; i++) {
                    list.Add(
                         new SetAllotmentsofFerryRecordResult {
                             RowID = AllotmentsofFerryRecordResultData.RowID,
                             wCounterRid = Convert.ToInt64(SelectedServiceCounter.Key),
                             wTicketNo = string.IsNullOrEmpty(FirstAlphabetoftheTktAllotment) ? i.ToString() : FirstAlphabetoftheTktAllotment + i.ToString(),
                             wSvCtrCode = AllotmentsofFerryRecordResultData.wCounterCName,
                             wExpiryDate = AllotmentsofFerryRecordResultData.wValidDate == null ? DateTime.MinValue : AllotmentsofFerryRecordResultData.wValidDate,
                             wTicketType = AllotmentsofFerryRecordResultData.wTicketTypeCode,
                             wRouteRid = AllotmentsofFerryRecordResultData.wRouteRid == null ? -1 : AllotmentsofFerryRecordResultData.wRouteRid,
                             wClassCd = AllotmentsofFerryRecordResultData.wFerryClassCode,
                             wAmount = AllotmentsofFerryRecordResultData.wAmount,
                             wAllotmentStatus = AllotmentsofFerryRecordResultData.wAllotmentStatusCode,
                             wStatus = AllotmentsofFerryRecordResultData.wStatus,
                             wCurrCode = AllotmentsofFerryRecordResultData.wCurrCode,
                             wRemark = string.IsNullOrEmpty(AllotmentsofFerryRecordResultData.wRemark) ? string.Empty : AllotmentsofFerryRecordResultData.wRemark,
                             wUpdBy = base.UpdateUserRid ?? 0,
                             wUpdDt = DateTime.Now,
                             wInitialsTkt = string.IsNullOrEmpty(FirstAlphabetoftheTktAllotment) ? string.Empty : FirstAlphabetoftheTktAllotment,
                             wTicketNum = i,
                         });
                }

                SetAllotmentsofFerryRecordRt rt = new SetAllotmentsofFerryRecordRt();
                rt.pLst = list.ToArray();
                rt.bActionType = ParamIn.bActionType.ToString().ToCharArray()[0];
                rt.bMainCompNo = LoginInfo.wCompMainNo;
                rt.bIp = LoginInfo.wCurrentIp;
                SetAllotmentsofFerryRecordRp _u = __repository.SetAllotmentsofFerryRecord(rt, ParamIn.bActionType);
                if (_u.msg == "OK") {
                    Run_CloseCommand();
                } else {
                    ShowMessage(DialogType.Error, _u.msg);
                }

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Allotments of Ferry Detail", ParamIn.bActionType.ToString(), ex.Message));
            } finally {
                IsBusy = false;
            }
            base.Run_SaveCommand();
        }
        #endregion

        #region CloseCommand
        public override bool Before_CloseCommand() {
            if (!IsDirty) {
                IsDirty = CompareFerryTicketAllotmentDtl();
            }
            bool result = base.Before_CloseCommand();
            if (!result) {
                Run_Base_Command(CommandLst.SaveCommand);
            }
            return result;
        }
        #endregion

        #region DeleteCommand
        public override void Run_DelCommand() {
            try {
                GetAllotmentsofFerryRecordResult _rec = _oldAllotmentsofFerryRecordResultData;
                List<SetAllotmentsofFerryRecordResult> list = new List<SetAllotmentsofFerryRecordResult>();
                list.Add(
                    new SetAllotmentsofFerryRecordResult {
                        RowID = _rec.RowID,
                        wAllotmentStatus = _rec.wAllotmentStatusCode,
                        wStatus = _rec.wStatus
                    });
                SetAllotmentsofFerryRecordRt rt = new SetAllotmentsofFerryRecordRt();
                rt.pLst = list.ToArray();
                rt.bActionType = 'D';
                rt.bIp = LoginInfo.wCurrentIp;
                __repository.SetAllotmentsofFerryRecord(rt, ActionType.DELETE);
                if (__repository.SetAllotmentsofFerryRecord(rt, ActionType.DELETE).msg.Equals("OK")) {
                    base.Run_DelCommand();
                    base.Run_CloseCommand();
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Ferry Ticket Allotment Delete", ex.Message));
            }
        }
        #endregion
        #endregion
        private bool CompareFerryTicketAllotmentDtl() {
            if (AllotmentsofFerryRecordResultData.wAllotmentStatusCode != _oldAllotmentsofFerryRecordResultData.wAllotmentStatusCode)
                return true;
            else if (FirstAlphabetoftheTktAllotment != null && FirstAlphabetoftheTktAllotment != _oldAllotmentsofFerryRecordResultData.wAllotmentStatusCode)
                return true;
            else if (AllotmentsofFerryRecordResultData.wAmount != _oldAllotmentsofFerryRecordResultData.wAmount)
                return true;
            else if (AllotmentsofFerryRecordResultData.wCurrCode != _oldAllotmentsofFerryRecordResultData.wCurrCode)
                return true;
            else if (AllotmentsofFerryRecordResultData.wFerryClassCode != _oldAllotmentsofFerryRecordResultData.wFerryClassCode)
                return true;
            else if (AllotmentsofFerryRecordResultData.wRemark != _oldAllotmentsofFerryRecordResultData.wRemark)
                return true;
            else if (AllotmentsofFerryRecordResultData.wRoute != _oldAllotmentsofFerryRecordResultData.wRoute)
                return true;
            else if (AllotmentsofFerryRecordResultData.wStatus != _oldAllotmentsofFerryRecordResultData.wStatus)
                return true;
            else if (AllotmentsofFerryRecordResultData.wCounterCName != _oldAllotmentsofFerryRecordResultData.wCounterCName)
                return true;
            else if (AllotmentsofFerryRecordResultData.wAllotmentTicketNo != _oldAllotmentsofFerryRecordResultData.wAllotmentTicketNo)
                return true;
            else if (AllotmentsofFerryRecordResultData.wTicketTypeCode != _oldAllotmentsofFerryRecordResultData.wTicketTypeCode)
                return true;
            else if (AllotmentsofFerryRecordResultData.wValidDate != null && AllotmentsofFerryRecordResultData.wValidDate != _oldAllotmentsofFerryRecordResultData.wValidDate)
                return true;

            return false;
        }
        private void LoadData() {
            IsBusy = true;
            try {
                TicketTypeLst = Helper.Utils.GetLookupList("FERRY_TICKET_TYPE");
                if (TicketTypeLst != null && TicketTypeLst.Count > 0)
                    TicketTypeLst = new ObservableCollection<Option>(TicketTypeLst.Where(obj => obj.Key == "SC" || obj.Key == "L"));
                FerryClassLst = Helper.Utils.GetLookupList("FERRY_CLASS");
                if (FerryClassLst != null && FerryClassLst.Count > 0)
                    FerryClassLst = new ObservableCollection<Option>(FerryClassLst.Where(obj => obj.Key == "E" || obj.Key == "S"));
                StatusLst = Helper.Utils.GetLookupList("FERRY_TICKET_STATUS");
                CurrencyLst = Helper.Utils.GetLookupList("CURRENCY");
                LoadRouteData();
                LoadServiceCounter();
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }

        }

        private void LoadRouteData() {
            ObservableCollection<Option> routeList = new ObservableCollection<Option>();
            var response = __repository.GetRoute(new GetRouteRt { bPageSize = int.MaxValue, pwLangCd = LoginInfo.wUsrSysLang, pwStatus = "A", pwVehicle = "FERRY", bIp = LoginInfo.wCurrentIp });
            routeList.Add(new Option { Title = string.Empty, Key = " " });
            if (response.msg.Equals("OK") && response.wRecordCount > 0) {
                foreach (var item in response.wLst)

                    if (item.wIsTwoWay == 'Y')
                        routeList.Add(new Option { Title = item.wRouteFrom + "<->" + item.wRouteTo, Key = item.RowID.ToString() });
                    else
                        routeList.Add(new Option { Title = item.wRouteFrom + "->" + item.wRouteTo, Key = item.RowID.ToString() });
            }
            RouteLst = routeList;
        }

        private void LoadServiceCounter() {
            ObservableCollection<Option> strCounterList = new ObservableCollection<Option>();
            strCounterList.Add(new Option { Title = string.Empty, Key = " " });

            if (SysInfo.mServiceCounter != null && SysInfo.mServiceCounter.Count > 0) {
                foreach (mServiceCounterModel item in SysInfo.mServiceCounter) {
                    strCounterList.Add(new Option { Title = item.wCode + " - " + item.wName, Key = item.RowID.ToString() });
                }
            }
            StrCounterLst = strCounterList;
        }


        public async void ShowRelatedBooking() {
            //Messenger.Default.Send((ParamIn.bData as GetAllotmentsofFerryRecordResult).wRefNo, ViewModelCode.WORK_LOGBOOK);
            //船票訂務  RefNo like 'F%'
            var request = new GetBookingFerryRt() {
                pBookingRefRid = (long)(ParamIn.bData as GetAllotmentsofFerryRecordResult).wBookingRid,
                bLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };
            var response = await this.bookingRepository.GetBookingFerryAsync(request);
            this.TryShowRelatedView(response.msg, response.wLst?.FirstOrDefault(), response.wLst?.FirstOrDefault()?.wBookingRid, typeof(BookingFerryDtlView));
        }

        private void TryShowRelatedView(string msg, object data, long? rowId, Type viewType, object pageActionType = null) {
            if (msg == "OK") {
                if (data != null && rowId.HasValue && (rowId.Value == -1 || rowId.Value > 0)) {
                    ModelBase _param = new ModelBase() { bData = data, bActionType = ActionType.UPDATE, bFunctionCd = FunctionCd, bRowID = rowId.Value, bPageActionType = pageActionType };
                    CreatePopup(viewType, "", _param, true, _param.bActionType);
                } else {
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }
            } else {
                ShowMessage(DialogType.Information, msg);
            }
        }
    }
}
