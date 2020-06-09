using CRM.Booking.BookingService;
using CRM.Booking.Service;
using CRM.Booking.View;
using CRM.Share.ViewModel;
using RollsMary.Base.ViewModel;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Threading.Tasks;

namespace CRM.Booking.ViewModel {
    public class FerryTicketsAllotmentDtlViewModel : ViewModelBase {
        #region CLEANUP
        public override void Cleanup() {
            if (__ucUpdatedbyVM != null) {
                __ucUpdatedbyVM.Cleanup();
            }

            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<FerryTicketsAllotmentDtlViewModel>(TypeKey);
            /**************************************************************/
        }
        #endregion

        #region FIELDS
        private IBookingRepository __repository;
        #endregion

        #region PROPERTY
        private UcUpdatedbyViewModel __ucUpdatedbyVM;
        public UcUpdatedbyViewModel UcUpdatedbyVM {
            get { return __ucUpdatedbyVM ?? (__ucUpdatedbyVM = new UcUpdatedbyViewModel()); }
        }

        private GetAllotmentsofFerryRecordResult __oldFerryTicketAllotmentResult = new GetAllotmentsofFerryRecordResult { wStatus = 'A' };
        private GetAllotmentsofFerryRecordResult __ferryTicketAllotmentResult;
        public GetAllotmentsofFerryRecordResult FerryTicketAllotmentResult {
            get { return __ferryTicketAllotmentResult ?? (__ferryTicketAllotmentResult = new GetAllotmentsofFerryRecordResult { wStatus = 'A' }); }
            set { Set(() => FerryTicketAllotmentResult, ref __ferryTicketAllotmentResult, value); }
        }

        private ObservableCollection<Option> __serviceCounterLst;
        public ObservableCollection<Option> ServiceCounterLst {
            get { return __serviceCounterLst; }
            set { Set(() => ServiceCounterLst, ref __serviceCounterLst, value); }
        }

        private ObservableCollection<Option> __ferryRouteLst;
        public ObservableCollection<Option> FerryRouteLst {
            get { return __ferryRouteLst; }
            set { Set(() => FerryRouteLst, ref __ferryRouteLst, value); }
        }

        private ObservableCollection<Option> __routeLst;
        public ObservableCollection<Option> RouteLst {
            get { return __routeLst; }
            set { Set(() => RouteLst, ref __routeLst, value); }
        }

        private ObservableCollection<Option> __ticketTypeLst;
        public ObservableCollection<Option> TicketTypeLst {
            get { return __ticketTypeLst; }
            set { Set(() => TicketTypeLst, ref __ticketTypeLst, value); }
        }

        private ObservableCollection<Option> __ferryClassLst;
        public ObservableCollection<Option> FerryClassLst {
            get { return __ferryClassLst; }
            set { Set(() => FerryClassLst, ref __ferryClassLst, value); }
        }

        private ObservableCollection<Option> __currencyLst;
        public ObservableCollection<Option> CurrencyLst {
            get { return __currencyLst; }
            set { Set(() => CurrencyLst, ref __currencyLst, value); }
        }

        private ObservableCollection<Option> __statusLst;
        public ObservableCollection<Option> StatusLst {
            get { return __statusLst; }
            set { Set(() => StatusLst, ref __statusLst, value); }
        }

        private Option __selectedServiceCounter;
        public Option SelectedServiceCounter {
            get { return __selectedServiceCounter; }
            set { Set(() => SelectedServiceCounter, ref __selectedServiceCounter, value); }
        }

        private string __serviceCounterName;
        public string ServiceCounterName {
            get { return __serviceCounterName; }
            set { Set(() => ServiceCounterName, ref __serviceCounterName, value); }
        }

        private Option __selectedRoute;
        public Option SelectedRoute {
            get { return __selectedRoute; }
            set {
                Set(() => SelectedRoute, ref __selectedRoute, value);
                FerryTicketAllotmentResult.wRouteRid = (value?.Key).TryParse<long>();
            }
        }

        private string __routeName;
        public string RouteName {
            get { return __routeName; }
            set { Set(() => RouteName, ref __routeName, value); }
        }

        private string __firstAlphabetoftheTktAllotment;
        public string FirstAlphabetoftheTktAllotment {
            get { return __firstAlphabetoftheTktAllotment; }
            set { Set(() => FirstAlphabetoftheTktAllotment, ref __firstAlphabetoftheTktAllotment, value); }
        }

        private int __firstTicketNo;
        public int FirstTicketNo {
            get { return __firstTicketNo; }
            set { Set(() => FirstTicketNo, ref __firstTicketNo, value); }
        }

        private int __lastTicketNo;
        public int LastTicketNo {
            get { return __lastTicketNo; }
            set { Set(() => LastTicketNo, ref __lastTicketNo, value); }
        }

        private bool __isAddMode;
        public bool IsAddMode {
            get { return __isAddMode; }
            set { Set(() => IsAddMode, ref __isAddMode, value); }
        }

        private bool __showBookingRefNo;
        public bool ShowBookingRefNo {
            get { return __showBookingRefNo; }
            set { Set(() => ShowBookingRefNo, ref __showBookingRefNo, value); }
        }

        private bool __isDetailEnable = true;
        public bool IsDetailEnable {
            get { return __isDetailEnable; }
            set { Set(() => IsDetailEnable, ref __isDetailEnable, value); }
        }
        #endregion

        #region CONSTRUCTOR
        public FerryTicketsAllotmentDtlViewModel(IBookingRepository pRepository) {
            __repository = pRepository;
        }
        #endregion

        #region OVERRIDE
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.ALLOTMENTOFFERRYRECORDDTL;
            ModuleTitle = "ALLOTMENTOFFERRYRECORDDTL";
            TitleName = Lang.typeALLOTMENTOFFERRYRECORDDTL_Core;

            base.Set_ViewModel();
        }

        public override void Preload() {
            Set_CommandEnable(CommandLst.SearchCommand, false);
            Set_CommandEnable(CommandLst.AddCommand, false);
            Set_CommandEnable(CommandLst.DelCommand, false);
            Set_CommandEnable(CommandLst.ResetCommand, false);

            this.OnLoaded();
        }

        private async void OnLoaded() {
            this.IsBusy = true;

            await this.LoadDropDownData();

            if (ParamIn.bActionType == ActionType.UPDATE) {
                IsAddMode = false;

                __oldFerryTicketAllotmentResult = (GetAllotmentsofFerryRecordResult)RollsMary.Share.Utils.CloneObject(ParamIn.bData);

                if (__oldFerryTicketAllotmentResult != null) {
                    FerryTicketAllotmentResult.RowID = __oldFerryTicketAllotmentResult.RowID;
                    FerryTicketAllotmentResult.wRoute = __oldFerryTicketAllotmentResult.wRoute;
                    FerryTicketAllotmentResult.wCounterCName = __oldFerryTicketAllotmentResult.wCounterCName;
                    FerryTicketAllotmentResult.wTicketTypeCode = __oldFerryTicketAllotmentResult.wTicketTypeCode;
                    FerryTicketAllotmentResult.wFerryClassCode = __oldFerryTicketAllotmentResult.wFerryClassCode;
                    FerryTicketAllotmentResult.wValidDate = __oldFerryTicketAllotmentResult.wValidDate == DateTime.MinValue ? null : __oldFerryTicketAllotmentResult.wValidDate;
                    FerryTicketAllotmentResult.wAmount = __oldFerryTicketAllotmentResult.wAmount;
                    FerryTicketAllotmentResult.wAllotmentStatusCode = __oldFerryTicketAllotmentResult.wAllotmentStatusCode;
                    FerryTicketAllotmentResult.wAllotmentTicketNo = __oldFerryTicketAllotmentResult.wAllotmentTicketNo;
                    FerryTicketAllotmentResult.wCrtBy = __oldFerryTicketAllotmentResult.wCrtBy;
                    FerryTicketAllotmentResult.wCurrCode = __oldFerryTicketAllotmentResult.wCurrCode;
                    FerryTicketAllotmentResult.wRemark = __oldFerryTicketAllotmentResult.wRemark;
                    FerryTicketAllotmentResult.wStatus = __oldFerryTicketAllotmentResult.wStatus;
                    FerryTicketAllotmentResult.wRefNo = __oldFerryTicketAllotmentResult.wRefNo;

                    UcUpdatedbyVM.IsShow = true;
                    UcUpdatedbyVM.wCreateDate = __oldFerryTicketAllotmentResult.wCrtDt;
                    UcUpdatedbyVM.wCreatedByCName = __oldFerryTicketAllotmentResult.wCreatedByCName;
                    UcUpdatedbyVM.wUpdDt = __oldFerryTicketAllotmentResult.wUpdDt;
                    UcUpdatedbyVM.wUpdByCName = __oldFerryTicketAllotmentResult.wUpdByCName;

                    ShowBookingRefNo = __oldFerryTicketAllotmentResult.wAllotmentStatusCode == "I";

                    SelectedRoute = RouteLst?.FirstOrDefault(item => item.Key == FerryTicketAllotmentResult.wRouteRid.ToString());

                    var _serviceCounterRID = SysInfo.mServiceCounter.FirstOrDefault(item => item.wName == __oldFerryTicketAllotmentResult.wCounterCName)?.RowID.ToString();
                    SelectedServiceCounter = ServiceCounterLst?.FirstOrDefault(item => item.Key == _serviceCounterRID);
                }
            } else {
                IsAddMode = true;

                FerryTicketAllotmentResult.wStatus = 'A';
                FerryTicketAllotmentResult.wAllotmentStatusCode = "N";
                FerryTicketAllotmentResult.wValidDate = DateTime.Now;
                FerryTicketAllotmentResult.wCounterCName = SysInfo.mServiceCounter.Where(obj => obj.RowID == LoginInfo.wServiceCounterRid).Select(obj => obj.wName).FirstOrDefault();
                FerryTicketAllotmentResult.wCurrCode = SysInfo.mServiceCounter.Where(x => x.RowID == LoginInfo.wServiceCounterRid).Select(y => y.wCurrCode).FirstOrDefault(); ;
                FerryTicketAllotmentResult.wCurrCode = FerryTicketAllotmentResult.wCurrCode.IsNull("HKD");

                __oldFerryTicketAllotmentResult.wStatus = FerryTicketAllotmentResult.wStatus;
                __oldFerryTicketAllotmentResult.wAllotmentStatusCode = FerryTicketAllotmentResult.wAllotmentStatusCode;
                __oldFerryTicketAllotmentResult.wCounterCName = FerryTicketAllotmentResult.wCounterCName;
                __oldFerryTicketAllotmentResult.wCurrCode = FerryTicketAllotmentResult.wCurrCode;

                SelectedServiceCounter = ServiceCounterLst?.FirstOrDefault(item => item.Key == LoginInfo.wServiceCounterRid.ToString());
            }

            Set_CommandEnable(CommandLst.DelCommand, this.CanDelete && string.Compare(FerryTicketAllotmentResult.wAllotmentStatusCode, "N", true) == 0);

            IsDetailEnable = FerryTicketAllotmentResult.wAllotmentStatusCode != "C";

            if (!this.IsDetailEnable) {
                Set_CommandEnable(CommandLst.SaveCommand, false);
            }

            this.IsInitState = false;
            this.IsBusy = false;

            base.Preload();
        }

        public override bool Before_SaveCommand() {
            //場館
            if (SelectedServiceCounter == null && !string.IsNullOrWhiteSpace(ServiceCounterName)) {
                SelectedServiceCounter = ServiceCounterLst.FirstOrDefault(item => item.Title == ServiceCounterName);
                if (SelectedServiceCounter == null) {
                    ServiceCounterName = string.Empty;
                    ShowMessage(DialogType.Warning, Lang.msgServiceCounterError);
                    return false;
                }
            }

            //航線
            if (SelectedRoute == null && !string.IsNullOrWhiteSpace(RouteName)) {
                SelectedRoute = RouteLst.FirstOrDefault(item => item.Title == RouteName);
                if (SelectedRoute == null) {
                    RouteName = string.Empty;
                    ShowMessage(DialogType.Warning, Lang.msgRouteError);
                    return false;
                }
            }

            if (IsAddMode) {
                if (string.IsNullOrWhiteSpace(FerryTicketAllotmentResult.wCounterCName)) {
                    ShowMessage(DialogType.Caution, Lang.msgServiceCounterError);
                    return false;
                } else if (string.IsNullOrWhiteSpace(FerryTicketAllotmentResult.wTicketTypeCode)) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.txtFerryTicketType));
                    return false;
                } else if (string.IsNullOrWhiteSpace(FerryTicketAllotmentResult.wFerryClassCode)) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.wFerryClass));
                    return false;
                } else if (string.IsNullOrWhiteSpace(FerryTicketAllotmentResult.wCurrCode)) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.wCurrency));
                    return false;
                } else if (FirstTicketNo <= 0) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.wFirstTicketNo));
                    return false;
                } else if (LastTicketNo <= 0) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.wLastTicketNo));
                    return false;
                } else if (FirstTicketNo >= LastTicketNo) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInvalidInputData, Lang.wLastTicketNo));
                    return false;
                } else if (string.IsNullOrWhiteSpace(FerryTicketAllotmentResult.wAllotmentStatusCode)) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.wStatus));
                    return false;
                }
            }

            return base.Before_SaveCommand();
        }

        public override async void Run_SaveCommand() {
            if (!this.IsBusy) {
                try {
                    var pUpdBy = base.UpdateUserRid ?? 0;
                    // 如果沒有經手人，拋出異常
                    if (pUpdBy <= 0)
                        throw new ArgumentException(Lang.global_msgMissActionCode);

                    this.IsBusy = true;

                    FirstAlphabetoftheTktAllotment = FirstAlphabetoftheTktAllotment.IsNull(string.Empty);

                    var _lst = new List<SetAllotmentsofFerryRecordResult>();
                    for (int TicketNo = FirstTicketNo; TicketNo <= LastTicketNo; TicketNo++) {
                        _lst.Add(new SetAllotmentsofFerryRecordResult {
                            RowID = FerryTicketAllotmentResult.RowID,
                            wCounterRid = SelectedServiceCounter.Key.TryParse<long>(),
                            wTicketNo = FirstAlphabetoftheTktAllotment + TicketNo.ToString(),
                            wSvCtrCode = FerryTicketAllotmentResult.wCounterCName,
                            wExpiryDate = FerryTicketAllotmentResult.wValidDate.GetValueOrDefault(),
                            wTicketType = FerryTicketAllotmentResult.wTicketTypeCode,
                            wRouteRid = FerryTicketAllotmentResult.wRouteRid.GetValueOrDefault(-1),
                            wClassCd = FerryTicketAllotmentResult.wFerryClassCode,
                            wAmount = FerryTicketAllotmentResult.wAmount,
                            wAllotmentStatus = FerryTicketAllotmentResult.wAllotmentStatusCode,
                            wStatus = FerryTicketAllotmentResult.wStatus,
                            wCurrCode = FerryTicketAllotmentResult.wCurrCode,
                            wRemark = FerryTicketAllotmentResult.wRemark.IsNull(string.Empty),
                            wInitialsTkt = FirstAlphabetoftheTktAllotment,
                            wTicketNum = TicketNo,
                            wUpdBy = pUpdBy,
                            wUpdDt = DateTime.Now,
                        });
                    }

                    var _rt = new SetAllotmentsofFerryRecordRt {
                        bActionType = ParamIn.bActionType.ToString()[0],
                        bMainCompNo = LoginInfo.wCompMainNo,
                        bIp = LoginInfo.wCurrentIp
                    };
                    _rt.pLst = _lst.ToArray();

                    var _rp = await Task.Run(() => __repository.SetAllotmentsofFerryRecord(_rt, ParamIn.bActionType));
                    if (_rp.msg != "OK") {
                        ShowMessage(DialogType.Error, _rp.msg);
                    } else {
                        ShowMessage(DialogType.Information, Lang.Msg_SaveSuccess);

                        Run_CloseCommand();
                    }
                } catch (Exception e) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Ferry Ticket Allotment", ParamIn.bActionType.ToString(), e.Message));
                } finally {
                    IsBusy = false;
                }
            }
        }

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

        public override async void Run_DelCommand() {
            try {
                if (__oldFerryTicketAllotmentResult != null) {
                    var pUpdBy = base.UpdateUserRid ?? 0;
                    // 如果沒有經手人，拋出異常
                    if (pUpdBy <= 0)
                        throw new ArgumentException(Lang.global_msgMissActionCode);

                    this.IsBusy = true;

                    var _rt = new SetAllotmentsofFerryRecordRt {
                        bActionType = 'D',
                        bMainCompNo = LoginInfo.wCompMainNo,
                        bIp = LoginInfo.wCurrentIp
                    };
                    _rt.pLst = new[] {
                        new SetAllotmentsofFerryRecordResult {
                            RowID = __oldFerryTicketAllotmentResult.RowID,
                            wAllotmentStatus = __oldFerryTicketAllotmentResult.wAllotmentStatusCode,
                            wStatus = 'T',
                            wUpdBy = pUpdBy,
                            wUpdDt = DateTime.Now
                        }
                    };

                    var _rp = await Task.Run(() => __repository.SetAllotmentsofFerryRecord(_rt, ActionType.DELETE));

                    if (_rp?.msg == "OK") {
                        base.Run_DelCommand();
                        base.Run_CloseCommand();
                    } else {
                        if (_rp != null)
                            ShowMessage(DialogType.Error, _rp.msg);
                    }
                }
            } catch (Exception e) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Ferry Ticket Allotment Delete", e.Message));
            } finally {
                this.IsBusy = false;
            }
        }
        #endregion

        #region EVENT
        public void OpenBooking() {
            //船票訂務  RefNo like 'F%'
            long? pBookingRid = (ParamIn.bData as GetAllotmentsofFerryRecordResult)?.wBookingRid;
            if (pBookingRid > 0) {
                var _param = new ModelBase() {
                    bRowID = pBookingRid.Value,
                    bActionType = ActionType.UPDATE,
                    bFunctionCd = FunctionCd
                };
                CreatePopup(typeof(BookingFerryDtlView), string.Empty, _param, true, _param.bActionType);
            } else {
                ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
            }
        }
        #endregion

        #region PRIVATE FUNCTION
        private async Task LoadDropDownData() {
            try {
                ObservableCollection<Option> _routeLst = null;
                ObservableCollection<Option> _serviceCounterLst = null;
                ObservableCollection<Option> _ticketTypeLst = null;
                ObservableCollection<Option> _ferryClassLst = null;
                ObservableCollection<Option> _currencyLst = null;
                ObservableCollection<Option> _statusLst = null;
                ObservableCollection<Option> _ferryRouteLst = null;

                await Task.Run(() => {
                    Parallel.Invoke(
                        () => _routeLst = this.LoadRouteLst(),
                        () => _serviceCounterLst = this.LoadServiceCounter(),
                        () => _ticketTypeLst = Helper.Utils.GetLookupList("FERRY_TICKET_TYPE"),
                        () => _ferryClassLst = Helper.Utils.GetLookupList("FERRY_CLASS"),
                        () => _currencyLst = Helper.Utils.GetLookupList("CURRENCY"),
                        () => _statusLst = Helper.Utils.GetLookupList("FERRY_TICKET_STATUS"),
                        () => _ferryRouteLst = Share.Global.OptionLst.RouteLst.GetFerryRouteLst(true));
                });

                this.RouteLst = _routeLst;
                this.ServiceCounterLst = _serviceCounterLst;
                this.TicketTypeLst = _ticketTypeLst;
                this.FerryClassLst = _ferryClassLst;
                this.CurrencyLst = _currencyLst;
                this.StatusLst = _statusLst;
                this.FerryRouteLst = _ferryRouteLst;

                this.TicketTypeLst.Remove(item => item.Key != string.Empty && item.Key != "SC" && item.Key != "L");
                this.FerryClassLst.Remove(item => item.Key != string.Empty && item.Key != "E" && item.Key != "S");
            } catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            }
        }

        private ObservableCollection<Option> LoadRouteLst() {
            var _rt = new GetRouteRt {
                bPageSize = int.MaxValue,
                pStatus = "",
                pVehicle = "FERRY",
                bLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };
            var _rp = __repository.GetRoute(_rt);

            var _lst = new ObservableCollection<Option> { new Option { Title = string.Empty, Key = string.Empty } };
            _lst.AddRange(_rp.wLst?.Select(item => new Option { Title = item.wRouteFrom + (item.wIsTwoWay == 'Y' ? "<->" : "->") + item.wRouteTo, Key = item.RowID.ToString(), IsEnabled = item.wStatus == 'A' }));

            return _lst;
        }

        private ObservableCollection<Option> LoadServiceCounter() {
            var _lst = new ObservableCollection<Option> { new Option { Title = string.Empty, Key = string.Empty } };
            _lst.AddRange(SysInfo.mServiceCounter?.Select(item => new Option { Title = item.wCode + " - " + item.wName, Key = item.RowID.ToString() }));

            return _lst;
        }

        private bool CompareFerryTicketAllotmentDtl() {
            if (FerryTicketAllotmentResult.wAllotmentStatusCode != __oldFerryTicketAllotmentResult.wAllotmentStatusCode)
                return true;
            else if (FirstAlphabetoftheTktAllotment != null && FirstAlphabetoftheTktAllotment != __oldFerryTicketAllotmentResult.wAllotmentStatusCode)
                return true;
            else if (FerryTicketAllotmentResult.wAmount != __oldFerryTicketAllotmentResult.wAmount)
                return true;
            else if (FerryTicketAllotmentResult.wCurrCode != __oldFerryTicketAllotmentResult.wCurrCode)
                return true;
            else if (FerryTicketAllotmentResult.wFerryClassCode != __oldFerryTicketAllotmentResult.wFerryClassCode)
                return true;
            else if (FerryTicketAllotmentResult.wRemark != __oldFerryTicketAllotmentResult.wRemark)
                return true;
            else if (FerryTicketAllotmentResult.wRoute != __oldFerryTicketAllotmentResult.wRoute)
                return true;
            else if (FerryTicketAllotmentResult.wStatus != __oldFerryTicketAllotmentResult.wStatus)
                return true;
            else if (FerryTicketAllotmentResult.wCounterCName != __oldFerryTicketAllotmentResult.wCounterCName)
                return true;
            else if (FerryTicketAllotmentResult.wAllotmentTicketNo != __oldFerryTicketAllotmentResult.wAllotmentTicketNo)
                return true;
            else if (FerryTicketAllotmentResult.wTicketTypeCode != __oldFerryTicketAllotmentResult.wTicketTypeCode)
                return true;
            else if (FerryTicketAllotmentResult.wValidDate != null && FerryTicketAllotmentResult.wValidDate != __oldFerryTicketAllotmentResult.wValidDate)
                return true;

            return false;
        }
        #endregion
    }
}
