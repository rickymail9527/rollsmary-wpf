using GalaSoft.MvvmLight.Command;
using RollsMary.Base.BaseService;
using RollsMary.Base.Model;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.ComponentModel;
using System.Linq;
using System.Threading.Tasks;
using System.Windows.Input;

namespace RollsMary.Base.ViewModel.UserControls.CRMBar {
    public class UcCRMBarAgentScheduleV2ViewModel : ViewModelBase {

        public override void Cleanup() {

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcCRMBarAgentScheduleViewModel>(TypeKey);
        }
        #region private properties

        private Service.BaseRepository __repository = new Service.BaseRepository();
        private AuthorizedModel __Authorized = null;
        public RelayCommand<object> ShowDtl_Command { get; private set; }
        #endregion private properties
        public UcCRMBarAgentScheduleV2ViewModel() {
            ShowDtl_Command = new RelayCommand<object>((param) => Check_Detail(param as string));


            wTitle = Lang.txtSchedule;
            wTitleImage = "/RollsMary.Share;Component/Resources/images/CRMBarImage/icn-schedule@2x.png";
        }

        #region commands
        private ICommand _SelectDateCommand;

        public ICommand SelectDateCommand {
            get {
                if (_SelectDateCommand == null) {

                    _SelectDateCommand = new RelayCommand<object>((param) => OnSelectDateComand(param));
                }
                return _SelectDateCommand;
            }
        }

        private ICommand _ClickLeftCommand;

        public ICommand ClickLeftCommand {
            get {
                if (_ClickLeftCommand == null) {
                    _ClickLeftCommand = new RelayCommand(OnClickLeftCommand);
                }
                return _ClickLeftCommand;
            }
        }

        private ICommand _ClickRightCommand;

        public ICommand ClickRightCommand {
            get {
                if (_ClickRightCommand == null) {
                    _ClickRightCommand = new RelayCommand(OnClickRightCommand);
                }
                return _ClickRightCommand;
            }
        }

        private ICommand _ClickTodayCommand;

        public ICommand ClickTodayCommand {
            get {
                if (_ClickTodayCommand == null) {
                    _ClickTodayCommand = new RelayCommand(OnClickTodayCommand);
                }
                return _ClickTodayCommand;
            }
        }

        private ICommand _PopDateCommand;

        public ICommand PopDateCommand {
            get {
                if (_PopDateCommand == null) {
                    _PopDateCommand = new RelayCommand(OnPopDateCommand);
                }
                return _PopDateCommand;
            }
        }





        private ICommand _CategoryFilterCommand;

        public ICommand CategoryFilterCommand {
            get {
                if (_CategoryFilterCommand == null) {
                    _CategoryFilterCommand = new RelayCommand<object>((param) => OnCategoryFilterCommand(param));
                }
                return _CategoryFilterCommand;
            }
        }


        private RelayCommand<object> __keyLocationCommand;
        public RelayCommand<object> KeyLocationCommand {
            get {
                if (__keyLocationCommand == null) { __keyLocationCommand = new RelayCommand<object>((prarm) => KeyLocationPress(prarm as string)); }
                return __keyLocationCommand;
            }
        }

        private RelayCommand<object> __keyActivityCommand;
        public RelayCommand<object> KeyActivityCommand {
            get {
                if (__keyActivityCommand == null) { __keyActivityCommand = new RelayCommand<object>((prarm) => KeyActivityPress(prarm as string)); }
                return __keyActivityCommand;
            }
        }

        #endregion commands

        #region getters and setters
        private string __wTitle;
        public string wTitle {
            get { return __wTitle; }
            set {
                Set(() => wTitle, ref __wTitle, value);
            }
        }

        private string __wTitleImage;
        public string wTitleImage {
            get { return __wTitleImage; }
            set {
                Set(() => wTitleImage, ref __wTitleImage, value);
            }
        }

        private string __wBeforeCount;
        public string wBeforeCount {
            get { return __wBeforeCount; }
            set {
                Set(() => wBeforeCount, ref __wBeforeCount, value);
                //UcSubHeaderShowBeforeVM.wSubTitle2 = wBeforeCount;
            }
        }

        private string __wNowCount;
        public string wNowCount {
            get { return __wNowCount; }
            set {
                Set(() => wNowCount, ref __wNowCount, value);
                UcSubHeaderShowNowVM.wSubTitle2 = wNowCount;
            }
        }

        private string __wAfterCount;
        public string wAfterCount {
            get { return __wAfterCount; }
            set {
                Set(() => wAfterCount, ref __wAfterCount, value);
                UcSubHeaderShowAfterVM.wSubTitle2 = wAfterCount;
            }
        }

        private List<BeforeItem> __BeforeList;
        public List<BeforeItem> BeforeList {
            get { return __BeforeList; }
            set {
                Set(() => BeforeList, ref __BeforeList, value);
            }
        }

        private List<NowItem> __NowList;
        public List<NowItem> NowList {
            get { return __NowList; }
            set {
                Set(() => NowList, ref __NowList, value);
            }
        }

        private List<AfterItem> __AfterList;
        public List<AfterItem> AfterList {
            get { return __AfterList; }
            set {
                Set(() => AfterList, ref __AfterList, value);
            }
        }

        private bool __IsPopDate = false;
        public bool IsPopDate {
            get { return __IsPopDate; }
            set {
                Set(() => IsPopDate, ref __IsPopDate, value);
            }
        }

        private DateTime _CurDateTime = DateTime.Now.Date;
        public DateTime CurDateTime {
            get { return _CurDateTime; }
            set {
                Set(() => CurDateTime, ref _CurDateTime, value);

                this.wLocationName = Lang.wLocation;
                GetAgentScheduleTable(wAgentCodeIn); IsPopDate = false;
            }
        }

        private bool __IsShowTab = false;
        public bool IsShowTab { get { return __IsShowTab; } set { Set(() => IsShowTab, ref __IsShowTab, value); } }

        private bool __IsShowBefore = false;
        public bool IsShowBefore { get { return __IsShowBefore; } set { Set(() => IsShowBefore, ref __IsShowBefore, value); } }

        private bool __IsShowNow = false;
        public bool IsShowNow { get { return __IsShowNow; } set { Set(() => IsShowNow, ref __IsShowNow, value); } }

        private bool __IsShowAfter = false;
        public bool IsShowAfter { get { return __IsShowAfter; } set { Set(() => IsShowAfter, ref __IsShowAfter, value); } }

        private UcCRMBarSubHeaderViewModel __UcSubHeaderShowBeforeVM;
        public UcCRMBarSubHeaderViewModel UcSubHeaderShowBeforeVM {
            get {
                if (__UcSubHeaderShowBeforeVM == null) {
                    __UcSubHeaderShowBeforeVM = new UcCRMBarSubHeaderViewModel();
                    __UcSubHeaderShowBeforeVM.wSubTitle = Lang.txtSchedule_Before;
                    //__UcSubHeaderShowBeforeVM.wSubTitle2 = "(0)";
                    __UcSubHeaderShowBeforeVM.PropertyChanged += __UcSubHeaderShowBeforeVM_PropertyChanged;
                }
                return __UcSubHeaderShowBeforeVM;
            }
        }

        private UcCRMBarSubHeaderViewModel __UcSubHeaderShowNowVM;
        public UcCRMBarSubHeaderViewModel UcSubHeaderShowNowVM {
            get {
                if (__UcSubHeaderShowNowVM == null) {
                    __UcSubHeaderShowNowVM = new UcCRMBarSubHeaderViewModel();
                    __UcSubHeaderShowNowVM.wSubTitle = Lang.txtSchedule_Now;
                    __UcSubHeaderShowNowVM.wSubTitle2 = "(0)";
                    __UcSubHeaderShowNowVM.PropertyChanged += __UcSubHeaderShowNowVM_PropertyChanged;
                }
                return __UcSubHeaderShowNowVM;
            }
        }

        private UcCRMBarSubHeaderViewModel __UcSubHeaderShowAfterVM;
        public UcCRMBarSubHeaderViewModel UcSubHeaderShowAfterVM {
            get {
                if (__UcSubHeaderShowAfterVM == null) {
                    __UcSubHeaderShowAfterVM = new UcCRMBarSubHeaderViewModel();
                    __UcSubHeaderShowAfterVM.wSubTitle = Lang.txtSchedule_After;
                    __UcSubHeaderShowAfterVM.wSubTitle2 = "(0)";
                    __UcSubHeaderShowAfterVM.PropertyChanged += __UcSubHeaderShowAfterVM_PropertyChanged;
                }
                return __UcSubHeaderShowAfterVM;
            }
        }

        private List<CRMBarScheduleTableLst> _ScheduleTableLst;
        public List<CRMBarScheduleTableLst> ScheduleTableLst {
            get { return _ScheduleTableLst; }
            set {
                Set(() => ScheduleTableLst, ref _ScheduleTableLst, value);
                RaisePropertyChanged("ScheduleTableLst");
            }


        }

        private List<CRMBarScheduleLst> _ScheduleLst;
        public List<CRMBarScheduleLst> ScheduleLst {
            get { return _ScheduleLst; }
            set {
                Set(() => ScheduleLst, ref _ScheduleLst, value);
                RaisePropertyChanged("ScheduleLst");
            }
        }

        private List<SUNCRM_GetAgentScheduleByDateResult> _SUNCRM_GetAgentScheduleByDateLst;
        public List<SUNCRM_GetAgentScheduleByDateResult> SUNCRM_GetAgentScheduleByDateLst {
            get { return _SUNCRM_GetAgentScheduleByDateLst; }
            set {
                Set(() => SUNCRM_GetAgentScheduleByDateLst, ref _SUNCRM_GetAgentScheduleByDateLst, value);
            }
        }

        private List<ScheduleLocationLst> _LocationDataLst;
        public List<ScheduleLocationLst> LocationDataLst {
            get { return _LocationDataLst; }
            set {
                Set(() => LocationDataLst, ref _LocationDataLst, value);
                RaisePropertyChanged("LocationDataLst");
            }
        }


        private ScheduleLocationLst __LocationData;
        public ScheduleLocationLst LocationData {
            get { return __LocationData; }
            set {
                Set(() => LocationData, ref __LocationData, value);

            }
        }




        private List<ScheduleActivityLst> _ActivityDataLst;
        public List<ScheduleActivityLst> ActivityDataLst {
            get { return _ActivityDataLst; }
            set {
                Set(() => ActivityDataLst, ref _ActivityDataLst, value);
                RaisePropertyChanged("Activity");
            }
        }


        private ScheduleActivityLst __ActivityData;
        public ScheduleActivityLst ActivityData {
            get { return __ActivityData; }
            set {
                Set(() => ActivityData, ref __ActivityData, value);

            }
        }



        private string __wYear;
        public string wYear {
            get { return __wYear; }
            set {
                Set(() => wYear, ref __wYear, value);
            }
        }

        private string __wMonth;
        public string wMonth {
            get { return __wMonth; }
            set {
                Set(() => wMonth, ref __wMonth, value);
            }
        }

        private string _wAgentCodeIn;
        public string wAgentCodeIn {
            get { return _wAgentCodeIn; }
            set {
                Set(() => wAgentCodeIn, ref _wAgentCodeIn, value);
            }
        }

        private string _wCheckInCount;
        public string wCheckInCount {
            get { return _wCheckInCount; }
            set {
                Set(() => wCheckInCount, ref _wCheckInCount, value);
            }
        }

        private string _wContactCount;
        public string wContactCount {
            get { return _wContactCount; }
            set {
                Set(() => wContactCount, ref _wContactCount, value);
            }
        }

        private string _wBookingCount;
        public string wBookingCount {
            get { return _wBookingCount; }
            set {
                Set(() => wBookingCount, ref _wBookingCount, value);
            }
        }

        private string _wRequestCount;
        public string wRequestCount {
            get { return _wRequestCount; }
            set {
                Set(() => wRequestCount, ref _wRequestCount, value);
            }
        }

        private CRMBarScheduleTableLst _curCRMBarScheduleTableLst;
        public CRMBarScheduleTableLst curCRMBarScheduleTableLst {
            get { return _curCRMBarScheduleTableLst; }
            set {
                Set(() => curCRMBarScheduleTableLst, ref _curCRMBarScheduleTableLst, value);
            }
        }

        private string _wCategoryFilterStr;
        public string wCategoryFilterStr {
            get { return _wCategoryFilterStr; }
            set {
                Set(() => wCategoryFilterStr, ref _wCategoryFilterStr, value);
                OnSelectDateComand(curCRMBarScheduleTableLst);
            }
        }

        public bool IsPopupLocationList { get { return (IsFocusLocationBtn || IsFocusLocationLst) && !__isLockLocationPopup; } }



        private bool __isFocusLocationBtn = false;
        public bool IsFocusLocationBtn {
            get { return __isFocusLocationBtn; }
            set {
                Set(() => IsFocusLocationBtn, ref __isFocusLocationBtn, value);
                RaisePropertyChanged("IsPopupLocationList");
            }
        }

        private bool __isFocusLocatioLst = false;
        public bool IsFocusLocationLst {
            get { return __isFocusLocatioLst; }
            set {
                Set(() => IsFocusLocationLst, ref __isFocusLocatioLst, value);
                RaisePropertyChanged("IsPopupLocationList");
            }
        }

        private bool __isLockLocationPopup = false;
        public bool IsLockLocationPopup {
            get { return __isLockLocationPopup; }
            set { Set(() => IsLockLocationPopup, ref __isLockLocationPopup, value); }
        }

        private int __LocationDataIndex = 0;
        public int LocationDataIndex { get { return __LocationDataIndex; } set { Set(() => LocationDataIndex, ref __LocationDataIndex, value); } }

        private string __wLocationName = Lang.wLocation;
        public string wLocationName {
            get { return __wLocationName; }
            set {
                Set(() => wLocationName, ref __wLocationName, value);
                OnSelectDateComand(curCRMBarScheduleTableLst);

            }
        }
        /// <summary>
        /// ///////////
        /// </summary>
        /// 
        public bool IsPopupActivityList { get { return (IsFocusActivityBtn || IsFocusActivityLst) && !__isLockActivityPopup; } }



        private bool __isFocusActivityBtn = false;
        public bool IsFocusActivityBtn {
            get { return __isFocusActivityBtn; }
            set {
                Set(() => IsFocusActivityBtn, ref __isFocusActivityBtn, value);
                RaisePropertyChanged("IsPopupActivityList");
            }
        }

        private bool __isFocusActivityLst = false;
        public bool IsFocusActivityLst {
            get { return __isFocusActivityLst; }
            set {
                Set(() => IsFocusActivityLst, ref __isFocusActivityLst, value);
                RaisePropertyChanged("IsPopupActivityList");
            }
        }

        private bool __isLockActivityPopup = false;
        public bool IsLockActivityPopup {
            get { return __isLockActivityPopup; }
            set { Set(() => IsLockActivityPopup, ref __isLockActivityPopup, value); }
        }

        private int __ActivityDataIndex = 0;
        public int ActivityDataIndex { get { return __ActivityDataIndex; } set { Set(() => ActivityDataIndex, ref __ActivityDataIndex, value); } }


        private DateTime __SelectedDate;
        public DateTime SelectedDate {
            get { return __SelectedDate; }
            set {
                Set(() => SelectedDate, ref __SelectedDate, value);

            }
        }

        #endregion

        #region public functions
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = "CRM_RIGHT_BAR";
        }
        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            switch (pFunctionCd) {
                default:
                    __Authorized = Authorized;
                    GalaSoft.MvvmLight.Messaging.Messenger.Default.Send<Model.Messages.AuthorizedMessage>(
                    new Model.Messages.AuthorizedMessage() { pAuthorized = __Authorized });
                    Show_Detail(pFunctionCd);
                    break;
            }
        }

        /// <summary>
        /// CRM Bar CRM曲尺預設資料保密，List有多個，只要填寫一次，所以要更新其他的Authorized
        /// </summary>
        /// <param name="pAuthorized"></param>
        public void UpdateAuthorized(AuthorizedModel pAuthorized) {
            __Authorized = pAuthorized;
        }
        #endregion public functions

        #region private functions
        private void Check_Detail(string DetailTitle) {
            switch (DetailTitle) {
                // 
                case "SHOWTAB":
                    if (!IsShowTab) {
                        AuthorizedModel _Authorized = __Authorized;
                        string _crmBarFunctionCd = "CRMBAR_SCHEDULE";
                        Check_ActionCodeProcess("VIEW", null, _crmBarFunctionCd, _Authorized);
                    } else {
                        Show_Detail(DetailTitle);
                    }                    
                    break;
                default:
                    Show_Detail(DetailTitle);
                    break;
            }
        }

        private void Show_Detail(string DetailTitle) {


            switch (DetailTitle) {
                // 個人資料
                case "SHOWTAB":
                case "CRMBAR_SCHEDULE":
                    IsShowTab = !IsShowTab;
                    if (IsShowTab) {
                        LoadData(wAgentCodeIn);
                    }
                    break;

                case "SHOWBEFORE":
                    IsShowBefore = !IsShowBefore;

                    break;

                case "SHOWNOW":
                    IsShowNow = !IsShowNow;

                    break;
                case "SHOWAFTER":
                    IsShowAfter = !IsShowAfter;

                    break;



            }
        }
        public void LoadData(string pAgentCodeIn) {
            if (wAgentCodeIn != pAgentCodeIn)
                wAgentCodeIn = pAgentCodeIn;
            if (IsShowTab) {
                GetAgentScheduleTable(pAgentCodeIn);
                GetAgentActivity(pAgentCodeIn);
                //GetAgentSchedule(pAgentCodeIn);
            }
        }

        public async void GetAgentScheduleTable(string pAgentCodeIn) {
            IsBusy = true;
            DateTime _FrmDate = CurDateTime.AddDays(-3).Date;
            DateTime _ToDate = CurDateTime.AddDays(+3).Date;

            this.wYear = _FrmDate.Year.ToString();
            this.wMonth = GetMonth(_FrmDate.Month.ToString());

            SUNCRM_GetAgentScheduleByDateRt _rt = new SUNCRM_GetAgentScheduleByDateRt() {
                AgentCodeIn = pAgentCodeIn,
                pFmDate = _FrmDate,
                pToDate = _ToDate

            };

            try {
                SUNCRM_GetAgentScheduleByDateRp _rtn = await __repository.SUNCRM_GetAgentScheduleByDate(_rt);
                List<CRMBarScheduleTableLst> _tbLst = new List<CRMBarScheduleTableLst>();




                //if (_rtn.wData.Count() > 0) {

                this.SUNCRM_GetAgentScheduleByDateLst = _rtn.wData.ToList();

                for (int i = 0; i < 7; i++) {
                    _tbLst.Add(new CRMBarScheduleTableLst {

                        wIsToday = (_FrmDate.AddDays(i).Date == DateTime.Now.Date),
                        wDate = _FrmDate.AddDays(i),
                        wWeekDay = GetWeekDay(_FrmDate.AddDays(i).DayOfWeek),
                        wDay = _FrmDate.AddDays(i).Day.ToString(),
                        wIsInOut = _rtn.wData.Where(x => x.wDate == _FrmDate.AddDays(i)
                                                 && x.wCategoryType == "GAMING"
                                                 && x.wCategoryDetailType == "IN_OUT").Any(),
                        wIsIn = _rtn.wData.Where(x => x.wDate == _FrmDate.AddDays(i)
                                                 && x.wCategoryType == "GAMING"
                                                 && x.wCategoryDetailType == "IN").Any(),
                        wIsOut = _rtn.wData.Where(x => x.wDate == _FrmDate.AddDays(i)
                                                 && x.wCategoryType == "GAMING"
                                                 && x.wCategoryDetailType == "Out").Any(),
                        wIsOn = _rtn.wData.Where(x => x.wDate == _FrmDate.AddDays(i)
                                                  && x.wCategoryType == "GAMING"
                                                  && x.wCategoryDetailType == "ON").Any(),
                        wIsOnFloor = _rtn.wData.Where(x => x.wDate == _FrmDate.AddDays(i)
                                                  && x.wCategoryType == "GAMING"
                                                  && x.wCategoryDetailType == "ON_FLOOR").Any(),
                        wIsInFloor = _rtn.wData.Where(x => x.wDate == _FrmDate.AddDays(i)
                                                 && x.wCategoryType == "GAMING"
                                                 && x.wCategoryDetailType == "IN_FLOOR").Any(),

                        wIsTel = _rtn.wData.Where(x => x.wDate == _FrmDate.AddDays(i)
                                                 && x.wCategoryType == "CONTACT"
                                                 && x.wCategoryDetailType == "CALL").Any(),
                        wIsContact = _rtn.wData.Where(x => x.wDate == _FrmDate.AddDays(i)
                                                 && x.wCategoryType == "CONTACT"
                                                 && x.wCategoryDetailType == "CONTACT").Any(),
                        wIsGift = _rtn.wData.Where(x => x.wDate == _FrmDate.AddDays(i)
                                                 && x.wCategoryType == "CONTACT"
                                                 && x.wCategoryDetailType == "GIFT").Any(),
                        wIsFlight = _rtn.wData.Where(x => x.wDate == _FrmDate.AddDays(i)
                                                 && x.wCategoryType == "BOOKING"
                                                 && x.wCategoryDetailType == "FLIGHT").Any(),
                        wIsLimo = _rtn.wData.Where(x => x.wDate == _FrmDate.AddDays(i)
                                                 && x.wCategoryType == "BOOKING"
                                                 && x.wCategoryDetailType == "LIMO").Any(),
                        wIsHotel = _rtn.wData.Where(x => x.wDate == _FrmDate.AddDays(i)
                                                 && x.wCategoryType == "BOOKING"
                                                 && x.wCategoryDetailType == "HOTEL").Any(),
                        wIsOther = _rtn.wData.Where(x => x.wDate == _FrmDate.AddDays(i)
                                                 && (x.wCategoryDetailType == "OTHERS" || x.wCategoryDetailType == "FERRY")
                                                 && x.wCategoryType == "BOOKING").Any(),
                        wIsComplain = _rtn.wData.Where(x => x.wDate == _FrmDate.AddDays(i)
                                                 && (x.wCategoryType == "COMPLAIN" || x.wCategoryType == "REQUEST")
                                                 && (x.wCategoryDetailType == "COMPLAIN" || x.wCategoryDetailType == "REQUEST")).Any(),
                        IsShowLeft = (i == 0),
                        IsShowRight = (i == 6)




                    });
                }


                this.ScheduleTableLst = _tbLst;





            } catch (Exception ex) {
                ShowMessage(DialogType.Error, ex.Message);

            } finally {
                IsBusy = false;
            }
            if (ScheduleTableLst != null) {
                curCRMBarScheduleTableLst = ScheduleTableLst[3];
                this.wLocationName = Lang.wLocation;
                this.LocationData = new ScheduleLocationLst();
                this.wCategoryFilterStr = "";
            }
        }



        public async void GetAgentActivity(string pAgentCodeIn) {

            try {
                List<ScheduleActivityLst> _lst = new List<ScheduleActivityLst>();

                SUNCRM_GetAgentActivityDateRp _rtn = await __repository.SUNCRM_GetAgentActivityDateAsync(new SUNCRM_GetAgentActivityDateRt {
                    AgentCodeIn = pAgentCodeIn,
                    pDate = DateTime.Now.Date
                });
                if (_rtn.wData.Count() > 0) {
                    SUNCRM_GetAgentActivityDateResult _data = new SUNCRM_GetAgentActivityDateResult();
                    _data = _rtn.wData.ToList().FirstOrDefault();

                    if (_data.wLastGamingStartDate != null)
                        _lst.Add(new ScheduleActivityLst {
                            wDate = _data.wLastGamingStartDate.Value,
                            wActivityStr = Lang.txtLastCheckin + " | " + _data.wLastGamingStartDate.Value.ToString("yyyy-MM-dd"),
                            wDateDiffStr = GetDateDiffDayStr(_data.wLastGamingStartDate.Value)

                        });

                    if (_data.wLastContactStartDate != null)
                        _lst.Add(new ScheduleActivityLst {
                            wDate = _data.wLastContactStartDate.Value,
                            wActivityStr = Lang.txtRecentContact + " | " + _data.wLastContactStartDate.Value.ToString("yyyy-MM-dd"),
                            wDateDiffStr = GetDateDiffDayStr(_data.wLastContactStartDate.Value)

                        });

                    if (_data.wLastBookingStartDate != null)
                        _lst.Add(new ScheduleActivityLst {
                            wDate = _data.wLastBookingStartDate.Value,
                            wActivityStr = Lang.txtRecentBooking + " | " + _data.wLastBookingStartDate.Value.ToString("yyyy-MM-dd"),
                            wDateDiffStr = GetDateDiffDayStr(_data.wLastBookingStartDate.Value)

                        });

                    if (_data.wLastComplainStartDate != null)
                        _lst.Add(new ScheduleActivityLst {
                            wDate = _data.wLastComplainStartDate.Value,
                            wActivityStr = Lang.txtRecentComplain + " | " + _data.wLastComplainStartDate.Value.ToString("yyyy-MM-dd"),
                            wDateDiffStr = GetDateDiffDayStr(_data.wLastComplainStartDate.Value)

                        });
                    if (_data.wNextGamingStartDate != null)
                        _lst.Add(new ScheduleActivityLst {
                            wDate = _data.wNextGamingStartDate.Value,
                            wActivityStr = Lang.txtComingCheckIn + " | " + _data.wNextGamingStartDate.Value.ToString("yyyy-MM-dd"),
                            wDateDiffStr = GetDateDiffDayStr(_data.wNextGamingStartDate.Value)

                        });

                    if (_data.wNextContactStartDate != null)
                        _lst.Add(new ScheduleActivityLst {
                            wDate = _data.wNextContactStartDate.Value,
                            wActivityStr = Lang.txtComingContact + " | " + _data.wNextContactStartDate.Value.ToString("yyyy-MM-dd"),
                            wDateDiffStr = GetDateDiffDayStr(_data.wNextContactStartDate.Value)

                        });

                    if (_data.wNextBookingStartDate != null)
                        _lst.Add(new ScheduleActivityLst {
                            wDate = _data.wNextBookingStartDate.Value,
                            wActivityStr = Lang.txtComingBooking + " | " + _data.wNextBookingStartDate.Value.ToString("yyyy-MM-dd"),
                            wDateDiffStr = GetDateDiffDayStr(_data.wNextBookingStartDate.Value)

                        });



                }


                this.ActivityDataLst = _lst;
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, ex.Message);
            }
        }

        private string GetDateDiffDayStr(DateTime pDate) {

            string _rtn = "";


            if (DateTime.Now.Date == pDate.Date) {
                _rtn = "(" + Lang.global_btnToday + ")";
            } else if (pDate.Date > DateTime.Now.Date) {
                _rtn = "(" + (pDate - DateTime.Now).TotalDays.ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT) + Lang.txtAfterDay + ")";
            } else if (pDate.Date < DateTime.Now.Date) {
                _rtn = "(" + (DateTime.Now - pDate).TotalDays.ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT) + Lang.txtBeforeDay + ")";
            }



            return _rtn;

        }


        public async void GetAgentSchedule(string pAgentCodeIn) {
            GetAgentCRMBarByKeyRt _rt = new GetAgentCRMBarByKeyRt() {
                AgentCodeIn = pAgentCodeIn
            };

            try {
                GetAgentScheduleRp _rtn = await __repository.GetAgentScheduleAsync(_rt);
                if (_rtn.wData.Count() > 0) {
                    List<SUNCRM_GetAgentScheduleResult> Lst = new List<SUNCRM_GetAgentScheduleResult>();
                    Lst = _rtn.wData.ToList();
                    DateTime Before24DateTime = DateTime.Now.AddHours(-24);
                    DateTime After24DateTime = DateTime.Now.Date.AddHours(24);

                    wNowCount = "(" + Lst.Where(x => x.wDatetime <= After24DateTime && x.wDatetime >= Before24DateTime).Count().ToString() + ")";
                    wAfterCount = "(" + Lst.Where(x => x.wStatus != "COMPLETED" && x.wDatetime > After24DateTime).Count().ToString() + ")";


                    List<AfterItem> _afterLst = new List<AfterItem>();



                    foreach (SUNCRM_GetAgentScheduleResult item in Lst.Where(x => x.wStatus != "COMPLETED" && x.wDatetime > After24DateTime)) {

                        _afterLst.Add(new AfterItem() {
                            wCategoryName = item.wCategoryName != string.Empty ? item.wCategoryName + " | " : string.Empty,
                            wLocationName = item.wLocationName != string.Empty ? item.wLocationName + " | " : string.Empty,
                            wRemark = item.wRemark != string.Empty ? item.wRemark + " | " : string.Empty,
                            wDateTimeRange = item.wDatetime.Value.ToString(ConstantString.STR_DATE) + " " + Lang.txtTo + " " + item.wEndDatetime.Value.ToString(ConstantString.STR_DATE),
                            wStatus = ScheduleStatusLst.Options.Where(x => x.Key.Equals(item.wStatus)).Select(x => x.Title).FirstOrDefault() ?? "",
                            wStatusColor = ScheduleStatusLst.Options.Where(x => x.Key.Equals(item.wStatus)).Select(x => x.wDescr).FirstOrDefault() ?? "",

                        });
                    }
                    if (_afterLst.Count > 0) AfterList = _afterLst;




                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, ex.Message);
            }
        }



        private void OnSelectDateComand(object pRecord) {

            new Task(() => {

                IsBusy = true;
                try {
                    List<CRMBarScheduleLst> _lst = new List<CRMBarScheduleLst>();

                    List<ScheduleLocationLst> _LocLst = new List<ScheduleLocationLst>();


                    if (((CRMBarScheduleTableLst)pRecord).wDate != SelectedDate) {

                        wLocationName = Lang.wLocation;

                        SelectedDate = ((CRMBarScheduleTableLst)pRecord).wDate;

                    }


                    curCRMBarScheduleTableLst = ((CRMBarScheduleTableLst)pRecord);

                    (from p in this.ScheduleTableLst select p).ToList()
                                              .ForEach(x => { x.wHeadColor = "#cfe4fc"; x.wBackColor = "Transparent"; });
                    ((CRMBarScheduleTableLst)pRecord).wHeadColor = "#b6c7d9";
                    ((CRMBarScheduleTableLst)pRecord).wBackColor = "#daebeb";


                    //_LocLst.Add(new ScheduleLocationLst {
                    //    wLocationName = Lang.wLocation
                    //});

                    //foreach (var Locateitem in this.SUNCRM_GetAgentScheduleByDateLst
                    //    .Where(x => x.wDate == ((CRMBarScheduleTableLst)pRecord).wDate)) {



                    //    string[] _region = Locateitem.wRegionLstStr.Split(',');
                    //    foreach (var item in _region) {

                    //        if (!_LocLst.Where(x => x.wLocationName == item).Any())
                    //            _LocLst.Add(new ScheduleLocationLst {
                    //                wLocationName = item
                    //            });

                    //    }




                    //}

                    var AgentScheduleByDateLst = this.SUNCRM_GetAgentScheduleByDateLst.Where(x => x.wDate == ((CRMBarScheduleTableLst)pRecord).wDate && (x.wCategoryType == wCategoryFilterStr || string.IsNullOrEmpty(wCategoryFilterStr) || (x.wCategoryType == "REQUEST" && wCategoryFilterStr == "COMPLAIN")));

                    foreach (var item in Share.Global.OptionLst.ScheduleLocationOptLst.OptionsAll) {
                        if (item.Key == "" || (item.Key == "Other" && AgentScheduleByDateLst.Where(x => IsOther(x.wRegionLstStr)).Any())
                            || AgentScheduleByDateLst.Where(x => x.wRegionLstStr.Contains(item.Title)).Any())
                            _LocLst.Add(new ScheduleLocationLst {
                                wLocationName = item.Title
                            });

                    }

                    if (wLocationName == Lang.txtOther)
                        AgentScheduleByDateLst = AgentScheduleByDateLst.Where(x => IsOther(x.wRegionLstStr));
                    else
                        AgentScheduleByDateLst = AgentScheduleByDateLst.Where(x => (x.wRegionLstStr.Contains(this.wLocationName) || this.wLocationName == Lang.wLocation || this.wLocationName == Lang.txtAll));



                    foreach (var item in AgentScheduleByDateLst) {

                        string _MentionTime = "";
                        if (DateTime.Now.Date == item.wStartDateTime.Value.Date && DateTime.Now < item.wStartDateTime) {
                            TimeSpan ts = DateTime.Now.Subtract(item.wStartDateTime.Value);
                            if (ts.TotalMinutes < 60) {
                                _MentionTime = "1" + Lang.txtWithInHour;
                            } else {
                                _MentionTime = ts.TotalHours.ToString() + Lang.txtAfterHour;
                            }
                        } else if (item.wStartDateTime > DateTime.Now) {

                            _MentionTime = (item.wStartDateTime.Value - DateTime.Now).TotalDays.ToString() + Lang.txtAfterDay;
                        }

                        _lst.Add(new CRMBarScheduleLst {
                            wStartDate = item.wStartDateTime == null ? "" : item.wStartDateTime.Value.ToString(ConstantString.STR_DATE_MONTHDAY),
                            wStartTime = item.wStartDateTime == null ? "" : item.wStartDateTime.Value.ToString(ConstantString.STR_DATE_HOURMIN),
                            wEndDate = item.wEndDateTime == null ? "" : item.wEndDateTime.Value.ToString(ConstantString.STR_DATE_MONTHDAY),
                            wEndTime = item.wEndDateTime == null ? "" : item.wEndDateTime.Value.ToString(ConstantString.STR_DATE_HOURMIN),
                            wNoEndTime = (item.wEndDateTime == null),
                            wIsPast = ((item.wStartDateTime == null && item.wEndDateTime == null) || DateTime.Now > item.wStartDateTime.Value),
                            wType = item.wCategoryDetailType,
                            wTypeImage = GetImg(item.wCategoryType + "_" + item.wCategoryDetailType),
                            wVisInOut = (item.wCategoryDetailType == "IN_OUT"),
                            wTitle = item.wCategoryName + " | " + item.wLocationName,
                            wDesc = item.wRemark,
                            wStatus = item.wStatus,
                            wStatusColor = GetStatusColor(item.wStatus),
                            wMentionTime = _MentionTime

                        });

                    }

                    this.ScheduleLst = _lst;
                    this.LocationDataLst = _LocLst;

                    var _ScheduleLstByLoc = this.SUNCRM_GetAgentScheduleByDateLst
                    .Where(x => (x.wRegionLstStr.Contains(this.wLocationName) || this.wLocationName == Lang.wLocation)
                        && x.wDate == ((CRMBarScheduleTableLst)pRecord).wDate);


                    this.wCheckInCount = Lang.txtInOutPlace + " (" + _ScheduleLstByLoc.Where(x => x.wCategoryType == "GAMING").Count() + ")";
                    this.wContactCount = Lang.txtContect + " (" + _ScheduleLstByLoc.Where(x => x.wCategoryType == "CONTACT").Count() + ")";
                    this.wBookingCount = Lang.global_txtShowAgentSummaryOrderService + " (" + _ScheduleLstByLoc.Where(x => x.wCategoryType == "BOOKING").Count() + ")";
                    this.wRequestCount = Lang.txtComplain_Request + " (" + _ScheduleLstByLoc.Where(x => x.wCategoryType == "COMPLAIN" || x.wCategoryType == "REQUEST").Count() + ")";








                } catch (Exception ex) {

                } finally {
                    IsBusy = false;
                }

            }).Start();

        }
        private void OnClickLeftCommand() {
            CurDateTime = CurDateTime.AddDays(-7);

        }

        private void OnClickRightCommand() {

            CurDateTime = CurDateTime.AddDays(7);

        }

        private void OnClickTodayCommand() {

            CurDateTime = DateTime.Now;

        }


        private void OnPopDateCommand() {

            this.IsPopDate = !this.IsPopDate;
        }



        private void OnCategoryFilterCommand(object pFilter) {

            if (this.wCategoryFilterStr == pFilter.ToString())
                this.wCategoryFilterStr = "";
            else
                this.wCategoryFilterStr = pFilter.ToString();

        }



        void __UcSubHeaderShowBeforeVM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "IsShowSub":
                    Check_Detail("SHOWBEFORE");
                    break;
            }
        }

        void __UcSubHeaderShowNowVM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "IsShowSub":
                    Check_Detail("SHOWNOW");
                    break;
            }
        }

        void __UcSubHeaderShowAfterVM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "IsShowSub":
                    Check_Detail("SHOWAFTER");
                    break;
            }
        }

        private string GetWeekDay(DayOfWeek pWeekDay) {
            string _rtn = "";

            switch (pWeekDay) {
                case DayOfWeek.Monday:
                    return Lang.txtCalender_Monday;
                case DayOfWeek.Tuesday:
                    return Lang.txtCalender_Tuesday;
                case DayOfWeek.Wednesday:
                    return Lang.txtCalender_Wednesday;
                case DayOfWeek.Thursday:
                    return Lang.txtCalender_Thursday;
                case DayOfWeek.Friday:
                    return Lang.txtCalender_Friday;
                case DayOfWeek.Saturday:
                    return Lang.txtCalender_Saturday;
                case DayOfWeek.Sunday:
                    return Lang.txtCalender_Sunday;
                default:
                    break;
            }

            return _rtn;


        }

        private string GetMonth(string pMonth) {
            string _rtn = "";

            switch (pMonth) {
                case "1":
                    _rtn = Lang.txtJanuary;
                    break;
                case "2":
                    _rtn = Lang.txtFebruary;
                    break;
                case "3":
                    _rtn = Lang.txtMarch;
                    break;
                case "4":
                    _rtn = Lang.txtApril;
                    break;
                case "5":
                    _rtn = Lang.txtMay;
                    break;
                case "6":
                    _rtn = Lang.txtJune;
                    break;
                case "7":
                    _rtn = Lang.txtJuly;
                    break;
                case "8":
                    _rtn = Lang.txtAugust;
                    break;
                case "9":
                    _rtn = Lang.txtSeptember;
                    break;
                case "10":
                    _rtn = Lang.txtOctober;
                    break;
                case "11":
                    _rtn = Lang.txtNovember;
                    break;
                case "12":
                    _rtn = Lang.txtDecember;
                    break;
                default:
                    break;
            }

            return _rtn;


        }

        private string GetImg(string pType) {
            string _rtn = "";
            string ImgPath = "pack://application:,,,/RollsMary.Share;component/Resources/Images/";
            switch (pType) {
                case "GAMING_IN_OUT":
                    _rtn = "";
                    break;
                case "GAMING_IN":
                    _rtn = ImgPath + "Calendar_In.png";
                    break;
                case "GAMING_OUT":
                    _rtn = ImgPath + "Calendar_Out.png";
                    break;
                case "GAMING_ON":
                    _rtn = ImgPath + "Calendar_On.png";
                    break;
                case "GAMING_ON_FLOOR":
                    _rtn = ImgPath + "Calendar_OnFloor.png";
                    break;
                case "GAMING_IN_FLOOR":
                    _rtn = ImgPath + "Calendar_InFloor.png";
                    break;
                case "CONTACT_CONTACT":
                    _rtn = ImgPath + "Calendar_Contact.png";
                    break;
                case "CONTACT_CALL":
                    _rtn = ImgPath + "Calendar_Phone.png";
                    break;
                case "CONTACT_GIFT":
                    _rtn = ImgPath + "Calendar_Gift.png";
                    break;
                case "BOOKING_HOTEL":
                    _rtn = ImgPath + "Calendar_Hotel.png";
                    break;
                case "BOOKING_FLIGHT":
                    _rtn = ImgPath + "Calendar_Transport.png";
                    break;
                case "BOOKING_LIMO":
                    _rtn = ImgPath + "Calendar_Car.png";
                    break;
                case "BOOKING_FERRY":
                case "BOOKING_OTHERS":
                    _rtn = ImgPath + "Calendar_OtherV2.png";
                    break;
                case "COMPLAIN_COMPLAIN":
                case "REQUEST_REQUEST":
                    _rtn = ImgPath + "Calendar_Complaints.png";
                    break;
            }


            return _rtn;
        }


        private string GetStatusColor(string pStatus) {
            string _rtn = "";

            /*

            離場 = 綠
            在場 = 紅
            待處理 = 紅
            處理中 = 黃
            已確認 = 綠
            未確認 = 紅
            未開始 = 紅
            未領取 = 紅
            已領取 = 綠
            已完成 = 綠

            紅 : E49394, 綠 : 8ABF78. 黃 : E4B75D  , 3隻色, 
            如果status 的文字mapping 唔到的, 就統一用紅色

            */

            switch (pStatus) {
                case null:
                    _rtn = "Transparent";
                    break;
                case "離場":
                case "已領取":
                case "已處理":
                case "已確認":
                case "已完成":
                    _rtn = "#8ABF78";
                    break;
                case "在場":
                case "未領取":
                case "未完成":
                case "未確認":
                case "待處理":
                case "未開始":
                    _rtn = "#E49394";
                    break;
                case "處理中":
                    _rtn = "#E4B75D";
                    break;
                default:
                    _rtn = "#E49394";
                    break;

            }

            return _rtn;
        }

        private void KeyLocationPress(string pKey) {
            if (LocationDataLst != null) {
                switch (pKey) {
                    case "Down":
                        if (!IsPopupLocationList) {
                            wLocationName = Lang.wLocation;

                            LocationDataIndex = -1;
                        }
                        if (LocationDataIndex >= LocationDataLst.Count) {
                            LocationDataIndex = LocationDataLst.Count;
                        } else {
                            LocationDataIndex = LocationDataIndex + 1;
                        }
                        break;
                    case "Up":
                        if (LocationDataIndex > 0) {
                            LocationDataIndex = LocationDataIndex - 1;
                        }
                        break;
                    case "Enter":
                        if (LocationData != null) {
                            wLocationName = LocationData.wLocationName;

                        }

                        IsFocusLocationBtn = false;
                        IsFocusLocationLst = false;
                        //RaisePropertyChanged("IsPopupList");
                        break;

                    case "Btn_GotFocus":
                        IsFocusLocationBtn = true;
                        break;
                    case "Btn_LostFocus":
                        IsFocusLocationBtn = false;
                        break;
                    case "Lst_GotFocus":
                        IsFocusLocationLst = true;
                        break;
                    case "Lst_LostFocus":
                        IsFocusLocationLst = false;
                        break;

                    default:
                        break;
                }
            }
        }


        private void KeyActivityPress(string pKey) {
            if (ActivityDataLst != null) {
                switch (pKey) {
                    case "Down":
                        if (!IsPopupActivityList) {


                            ActivityDataIndex = -1;
                        }
                        if (ActivityDataIndex >= ActivityDataLst.Count) {
                            ActivityDataIndex = ActivityDataLst.Count;
                        } else {
                            ActivityDataIndex = ActivityDataIndex + 1;
                        }
                        break;
                    case "Up":
                        if (ActivityDataIndex > 0) {
                            ActivityDataIndex = ActivityDataIndex - 1;
                        }
                        break;
                    case "Enter":
                        if (ActivityData != null) {
                            // wLocationName = LocationData.wLocationName;
                            CurDateTime = ActivityData.wDate;

                        }

                        IsFocusActivityBtn = false;
                        IsFocusActivityLst = false;
                        //RaisePropertyChanged("IsPopupList");
                        break;

                    case "Btn_GotFocus":
                        IsFocusActivityBtn = true;
                        break;
                    case "Btn_LostFocus":
                        IsFocusActivityBtn = false;
                        break;
                    case "Lst_GotFocus":
                        IsFocusActivityLst = true;
                        break;
                    case "Lst_LostFocus":
                        IsFocusActivityLst = false;
                        break;

                    default:
                        break;
                }
            }
        }

        private bool IsOther(string pRegionStr) {

            bool _isOther = false;

            if (string.IsNullOrEmpty(pRegionStr)) return true;

            string[] _str = pRegionStr.Split(',');

            foreach (var item in _str) {
                if (Share.Global.OptionLst.ScheduleLocationOptLst.Options.Where(x => x.Title == item).Any())
                    _isOther = true;

            }



            return _isOther;
        }


        #endregion private functions
    }


}
