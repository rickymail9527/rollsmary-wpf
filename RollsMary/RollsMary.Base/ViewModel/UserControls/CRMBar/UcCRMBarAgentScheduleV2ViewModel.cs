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

        private DateTime _CurDateTime = DateTime.Now.Date;
        public DateTime CurDateTime { get { return _CurDateTime; } set { Set(() => CurDateTime, ref _CurDateTime, value); } }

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

        #endregion

        #region public functions
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = "UCAGENTAUTH";
        }
        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            switch (pFunctionCd) {
                default:
                    __Authorized = Authorized;
                    GalaSoft.MvvmLight.Messaging.Messenger.Default.Send<Model.Messages.AuthorizedMessage>(
                    new Model.Messages.AuthorizedMessage() { pAuthorized = Authorized });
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
                    AuthorizedModel _Authorized = __Authorized;
                    string _crmBarFunctionCd = "CRMBAR_SCHEDULE";
                    Check_ActionCodeProcess("VIEW", null, _crmBarFunctionCd, _Authorized);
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
            this.wAgentCodeIn = pAgentCodeIn;
            GetAgentAgentScheduleTable(pAgentCodeIn);
            GetAgentAgentSchedule(pAgentCodeIn);
        }

        public async void GetAgentAgentScheduleTable(string pAgentCodeIn) {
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
                                                 && x.wCategoryType == "FLIGHT"
                                                 && x.wCategoryDetailType == "COMPLAIN").Any(),
                        wIsLimo = _rtn.wData.Where(x => x.wDate == _FrmDate.AddDays(i)
                                                 && x.wCategoryType == "LIMO"
                                                 && x.wCategoryDetailType == "COMPLAIN").Any(),
                        wIsHotel = _rtn.wData.Where(x => x.wDate == _FrmDate.AddDays(i)
                                                 && x.wCategoryType == "HOTEL"
                                                 && x.wCategoryDetailType == "COMPLAIN").Any(),
                        wIsOther = _rtn.wData.Where(x => x.wDate == _FrmDate.AddDays(i)
                                                 && (x.wCategoryType == "OTHERS" || x.wCategoryType == "FERRY")
                                                 && x.wCategoryDetailType == "COMPLAIN").Any(),
                        wIsComplain = _rtn.wData.Where(x => x.wDate == _FrmDate.AddDays(i)
                                                 && x.wCategoryType == "COMPLAIN"
                                                 && x.wCategoryDetailType == "COMPLAIN").Any(),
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

            OnSelectDateComand(ScheduleTableLst[3]);
        }

        public async void GetAgentAgentSchedule(string pAgentCodeIn) {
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

                    //wBeforeCount = "(" + Lst.Where(x => x.wStatus.Equals("COMPLETED")).Count().ToString() + ")";
                    wNowCount = "(" + Lst.Where(x => x.wDatetime <= After24DateTime && x.wDatetime >= Before24DateTime).Count().ToString() + ")";
                    wAfterCount = "(" + Lst.Where(x => x.wStatus != "COMPLETED" && x.wDatetime > After24DateTime).Count().ToString() + ")";

                    //List<BeforeItem> _beforeLst = new List<BeforeItem>();
                    //List<NowItem> _nowLst = new List<NowItem>();
                    List<AfterItem> _afterLst = new List<AfterItem>();

                    //foreach (SUNCRM_GetAgentScheduleResult item
                    //    in Lst
                    //        //.Where(x => x.wStatus.Equals("COMPLETED"))
                    //        .Where(x => x.wDatetime < Before24DateTime)
                    //        .OrderByDescending(x => x.wDatetime)
                    //        .Take(10)
                    //        .OrderBy(x => x.wDatetime)) {

                    //    _beforeLst.Add(new BeforeItem() {
                    //        wCategoryName = item.wCategoryName != string.Empty ? item.wCategoryName + " | " : string.Empty,
                    //        wLocationName = item.wLocationName != string.Empty ? item.wLocationName + " | " : string.Empty,
                    //        wRemark = item.wRemark != string.Empty ? item.wRemark + " | " : string.Empty,
                    //        wDateTime = item.wDatetime.Value.ToString(ConstantString.STR_DATEMINUTE)

                    //    });
                    //}
                    //if (_beforeLst.Count > 0) BeforeList = _beforeLst;

                    //foreach (SUNCRM_GetAgentScheduleResult item in Lst.Where(x => x.wDatetime <= After24DateTime && x.wDatetime >= Before24DateTime)) {

                    //    _nowLst.Add(new NowItem() {
                    //        wCategoryName = item.wCategoryName != string.Empty ? item.wCategoryName + " | " : string.Empty,
                    //        wLocationName = item.wLocationName != string.Empty ? item.wLocationName + " | " : string.Empty,
                    //        wRemark = item.wRemark != string.Empty ? item.wRemark + " | " : string.Empty,
                    //        wStatus = ScheduleStatusLst.Options.Where(x => x.Key.Equals(item.wStatus)).Select(x => x.Title).FirstOrDefault() ?? "",
                    //        wStatusColor = ScheduleStatusLst.Options.Where(x => x.Key.Equals(item.wStatus)).Select(x => x.wDescr).FirstOrDefault() ?? "",
                    //        wAlertVis = DateTime.Now >= item.wDatetime.Value.AddHours(-2) && DateTime.Now <= item.wDatetime.Value ? Visibility.Visible : Visibility.Collapsed,
                    //        wTime = item.wDatetime.Value.ToString(ConstantString.STR_DATE_HOURMIN)

                    //    });
                    //}
                    //if (_nowLst.Count > 0) NowList = _nowLst;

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

            IsBusy = true;

            List<CRMBarScheduleLst> _lst = new List<CRMBarScheduleLst>();

            (from p in this.ScheduleTableLst select p).ToList()
                                      .ForEach(x => { x.wHeadColor = "#cfe4fc"; x.wBackColor = "Transparent"; });
            ((CRMBarScheduleTableLst)pRecord).wHeadColor = "#b6c7d9";
            ((CRMBarScheduleTableLst)pRecord).wBackColor = "#daebeb";

            foreach (var item in this.SUNCRM_GetAgentScheduleByDateLst
                .Where(x => x.wDate == ((CRMBarScheduleTableLst)pRecord).wDate)) {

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
            IsBusy = false

        }
        private void OnClickLeftCommand() {
            CurDateTime = CurDateTime.AddDays(-7);
            GetAgentAgentScheduleTable(wAgentCodeIn);
        }

        private void OnClickRightCommand() {

            CurDateTime = CurDateTime.AddDays(7);
            GetAgentAgentScheduleTable(wAgentCodeIn);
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
                    _rtn = ImgPath + "Calendar_Flight.png";
                    break;
                case "BOOKING_LIMO":
                    _rtn = ImgPath + "Calendar_Car.png";
                    break;
                case "BOOKING_FERRY":
                case "BOOKING_OTHERS":
                    _rtn = ImgPath + "Calendar_Other.png";
                    break;
                case "COMPLAIN_COMPLAIN":
                    _rtn = ImgPath + "Calendar_Complaints.png";
                    break;
            }


            return _rtn;
        }


        private string GetStatusColor(string pStatus) {
            string _rtn = "";

            switch (pStatus) {
                case "在場":
                case "未領取":
                case "已處理":
                case "未確認":
                    _rtn = "#89bf75";
                    break;
                case "進場":
                case "已領取":
                case "未完成":
                case "已確認":
                    _rtn = "#e59393";
                    break;

            }

            return _rtn;
        }

        #endregion private functions
    }

    //public class BeforeItem2 {
    //    public string wCategoryName { get; set; }
    //    public string wRemark { get; set; }
    //    public string wLocationName { get; set; }
    //    //public string wStatus { get; set; }
    //    public string wDateTime { get; set; }

    //}

    //public class NowItem2 {
    //    public string wTime { get; set; }
    //    public string wCategoryName { get; set; }
    //    public string wRemark { get; set; }
    //    public string wLocationName { get; set; }
    //    public string wStatus { get; set; }
    //    public Visibility wAlertVis { get; set; }
    //    public string wStatusColor { get; set; }

    //}

    //public class AfterItem2 {
    //    public string wCategoryName { get; set; }
    //    public string wRemark { get; set; }
    //    public string wLocationName { get; set; }
    //    public string wStatus { get; set; }
    //    public string wStatusColor { get; set; }
    //    public string wDateTimeRange { get; set; }


    //}
}
