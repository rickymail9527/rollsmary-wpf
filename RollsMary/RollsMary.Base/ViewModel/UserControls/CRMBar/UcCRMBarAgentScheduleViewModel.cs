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
using System.Windows;

namespace RollsMary.Base.ViewModel.UserControls.CRMBar {
    public class UcCRMBarAgentScheduleViewModel : ViewModelBase {

        public override void Cleanup() {

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcCRMBarAgentScheduleViewModel>(TypeKey);
        }
        #region private properties

        private Service.BaseRepository __repository = new Service.BaseRepository();
        private AuthorizedModel __Authorized = null;
        public RelayCommand<object> ShowDtl_Command { get; private set; }
        #endregion private properties
        public UcCRMBarAgentScheduleViewModel() {
            ShowDtl_Command = new RelayCommand<object>((param) => Check_Detail(param as string));


            wTitle = Lang.txtSchedule;
            wTitleImage = "/RollsMary.Share;Component/Resources/images/CRMBarImage/icn-schedule@2x.png";
        }

        #region commands


        #endregion commands

        #region getters and setters
        private string __wAgentCodeIn;
        public string wAgentCodeIn {
            get { return __wAgentCodeIn; }
            set {
                Set(() => wAgentCodeIn, ref __wAgentCodeIn, value);
            }
        }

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
                    if (IsShowTab) {
                        GetAgentAgentSchedule(wAgentCodeIn);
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


        public async void GetAgentAgentSchedule(string pAgentCodeIn) {
            if (wAgentCodeIn != pAgentCodeIn)
                wAgentCodeIn = pAgentCodeIn;

            if (IsShowTab) {
                IsBusy = true;

                GetAgentCRMBarByKeyRt _rt = new GetAgentCRMBarByKeyRt() {
                    AgentCodeIn = pAgentCodeIn
                };

                try {
                    GetAgentScheduleRp _rtn = await __repository.GetAgentScheduleAsync(_rt);
                    if (_rtn.wData != null) {
                        List<SUNCRM_GetAgentScheduleResult> Lst = new List<SUNCRM_GetAgentScheduleResult>();
                        Lst = _rtn.wData.ToList();
                        DateTime Before24DateTime = DateTime.Now.AddHours(-24);
                        DateTime After24DateTime = DateTime.Now.Date.AddHours(24);

                        //wBeforeCount = "(" + Lst.Where(x => x.wStatus.Equals("COMPLETED")).Count().ToString() + ")";
                        wNowCount = "(" + Lst.Where(x => x.wDatetime <= After24DateTime && x.wDatetime >= Before24DateTime).Count().ToString() + ")";
                        wAfterCount = "(" + Lst.Where(x => x.wStatus != "COMPLETED" && x.wDatetime > After24DateTime).Count().ToString() + ")";

                        List<BeforeItem> _beforeLst = new List<BeforeItem>();
                        List<NowItem> _nowLst = new List<NowItem>();
                        List<AfterItem> _afterLst = new List<AfterItem>();

                        foreach (SUNCRM_GetAgentScheduleResult item
                            in Lst
                                //.Where(x => x.wStatus.Equals("COMPLETED"))
                                .Where(x => x.wDatetime < Before24DateTime)
                                .OrderByDescending(x => x.wDatetime)
                                .Take(10)
                                .OrderBy(x => x.wDatetime)) {

                            _beforeLst.Add(new BeforeItem() {
                                wCategoryName = item.wCategoryName != string.Empty ? item.wCategoryName + " | " : string.Empty,
                                wLocationName = item.wLocationName != string.Empty ? item.wLocationName + " | " : string.Empty,
                                wRemark = item.wRemark != string.Empty ? item.wRemark + " | " : string.Empty,
                                wDateTime = item.wDatetime.Value.ToString(ConstantString.STR_DATEMINUTE)

                            });
                        }
                        if (_beforeLst.Count > 0) BeforeList = _beforeLst;

                        foreach (SUNCRM_GetAgentScheduleResult item in Lst.Where(x => x.wDatetime <= After24DateTime && x.wDatetime >= Before24DateTime)) {

                            _nowLst.Add(new NowItem() {
                                wCategoryName = item.wCategoryName != string.Empty ? item.wCategoryName + " | " : string.Empty,
                                wLocationName = item.wLocationName != string.Empty ? item.wLocationName + " | " : string.Empty,
                                wRemark = item.wRemark != string.Empty ? item.wRemark + " | " : string.Empty,
                                wStatus = ScheduleStatusLst.Options.Where(x => x.Key.Equals(item.wStatus)).Select(x => x.Title).FirstOrDefault() ?? "",
                                wStatusColor = ScheduleStatusLst.Options.Where(x => x.Key.Equals(item.wStatus)).Select(x => x.wDescr).FirstOrDefault() ?? "",
                                wAlertVis = DateTime.Now >= item.wDatetime.Value.AddHours(-2) && DateTime.Now <= item.wDatetime.Value ? Visibility.Visible : Visibility.Collapsed,
                                wTime = item.wDatetime.Value.ToString(ConstantString.STR_DATE_HOURMIN)

                            });
                        }
                        if (_nowLst.Count > 0) NowList = _nowLst;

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
                } finally {
                    IsBusy = false;
                }
            }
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
        #endregion private functions
    }

    public class BeforeItem {
        public string wCategoryName { get; set; }
        public string wRemark { get; set; }
        public string wLocationName { get; set; }
        //public string wStatus { get; set; }
        public string wDateTime { get; set; }

    }

    public class NowItem {
        public string wTime { get; set; }
        public string wCategoryName { get; set; }
        public string wRemark { get; set; }
        public string wLocationName { get; set; }
        public string wStatus { get; set; }
        public Visibility wAlertVis { get; set; }
        public string wStatusColor { get; set; }

    }

    public class AfterItem {
        public string wCategoryName { get; set; }
        public string wRemark { get; set; }
        public string wLocationName { get; set; }
        public string wStatus { get; set; }
        public string wStatusColor { get; set; }
        public string wDateTimeRange { get; set; }


    }
}
