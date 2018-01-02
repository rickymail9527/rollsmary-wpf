using GalaSoft.MvvmLight.Command;
using RollsMary.Base.BaseService;
using RollsMary.Base.Model;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.ComponentModel;
using System.Linq;
using System.Threading.Tasks;

namespace RollsMary.Base.ViewModel.UserControls.CRMBar {
    public class UcCRMBarAgentCheckinActivitiesViewModel : ViewModelBase {

        public override void Cleanup() {

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcCRMBarAgentCheckinActivitiesViewModel>(TypeKey);
        }

        #region private properties

        private Service.BaseRepository __repository = new Service.BaseRepository();
        private AuthorizedModel __Authorized = null;
        #endregion private properties

        public UcCRMBarAgentCheckinActivitiesViewModel() {
            ShowDtl_Command = new RelayCommand<object>((param) => Check_Detail(param as string));

            wTitle = Lang.txtCheckInActivity;
            wTitleImage = "/RollsMary.Share;Component/Resources/images/CRMBarImage/combined-shape.png";
        }

        #region commands

        public RelayCommand<object> ShowDtl_Command { get; private set; }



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

        private bool __IsShowSub;
        public bool IsShowSub {
            get { return __IsShowSub; }
            set {
                Set(() => IsShowSub, ref __IsShowSub, value);
            }
        }

        private bool __IsShowIn;
        public bool IsShowIn {
            get { return __IsShowIn; }
            set {
                Set(() => IsShowIn, ref __IsShowIn, value);
            }
        }

        private bool __IsShowOut;
        public bool IsShowOut {
            get { return __IsShowOut; }
            set {
                Set(() => IsShowOut, ref __IsShowOut, value);
            }
        }

        private string __wOnSiteCount;
        public string wOnSiteCount {
            get { return __wOnSiteCount; }
            set {
                Set(() => wOnSiteCount, ref __wOnSiteCount, value);

                UcSubHeaderInVM.wSubTitle2 = wOnSiteCount;
            }
        }

        private string __wOutSiteCount;
        public string wOutSiteCount {
            get { return __wOutSiteCount; }
            set {
                Set(() => wOutSiteCount, ref __wOutSiteCount, value);
                UcSubHeaderOutVM.wSubTitle2 = wOutSiteCount;
            }
        }

        private List<DetailList> __InDetailList;
        public List<DetailList> InDetailList {
            get { return __InDetailList; }
            set {
                Set(() => InDetailList, ref __InDetailList, value);
            }
        }

        private List<DetailList> __OutDetailList;
        public List<DetailList> OutDetailList {
            get { return __OutDetailList; }
            set {
                Set(() => OutDetailList, ref __OutDetailList, value);
            }
        }

        private List<SUNCRM_GetAgentCheckinActivitiesResult> __CheckinList;
        public List<SUNCRM_GetAgentCheckinActivitiesResult> CheckinList {
            get { return __CheckinList; }
            set {
                Set(() => CheckinList, ref __CheckinList, value);
            }
        }

        private List<SUNCRM_GetAgentCheckinActivitiesDtlResult> __CheckinDtlList;
        public List<SUNCRM_GetAgentCheckinActivitiesDtlResult> CheckinDtlList {
            get { return __CheckinDtlList; }
            set {
                Set(() => CheckinDtlList, ref __CheckinDtlList, value);
            }
        }

        private UcCRMBarSubHeaderViewModel __UcSubHeaderInVM;
        public UcCRMBarSubHeaderViewModel UcSubHeaderInVM {
            get {
                if (__UcSubHeaderInVM == null) {
                    __UcSubHeaderInVM = new UcCRMBarSubHeaderViewModel();
                    __UcSubHeaderInVM.wSubTitle = Lang.txtOnSite;
                    __UcSubHeaderInVM.wSubTitle2 = "(0)";
                    __UcSubHeaderInVM.PropertyChanged += __UcSubHeaderInVM_PropertyChanged;
                }
                return __UcSubHeaderInVM;
            }
        }

        private UcCRMBarSubHeaderViewModel __UcSubHeaderOutVM;
        public UcCRMBarSubHeaderViewModel UcSubHeaderOutVM {
            get {
                if (__UcSubHeaderOutVM == null) {
                    __UcSubHeaderOutVM = new UcCRMBarSubHeaderViewModel();
                    __UcSubHeaderOutVM.wSubTitle = Lang.txtOutSite;
                    __UcSubHeaderOutVM.wSubTitle2 = "(0)";
                    __UcSubHeaderOutVM.PropertyChanged += __UcSubHeaderOutVM_PropertyChanged;
                }
                return __UcSubHeaderOutVM;
            }
        }


        #endregion

        #region public functions
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = "CRM_RIGHT_BAR";
        }


        public async void LoadAgentCheckInActivities(string pAgentCodeIn) {
            if (wAgentCodeIn != pAgentCodeIn)
                wAgentCodeIn = pAgentCodeIn;

            if (IsShowSub) {
                IsBusy = true;

                GetAgentCRMBarByKeyRt _rt = new GetAgentCRMBarByKeyRt() {
                    AgentCodeIn = pAgentCodeIn
                };

                try {

                    var _Task_Activities = __repository.GetAgentCheckinActivitiesAsync(_rt);
                    var _Task_ActivitiesDtl = __repository.GetAgentCheckinActivitiesDtlAsync(_rt);

                    await Task.WhenAll(_Task_Activities, _Task_ActivitiesDtl);

                    GetAgentCheckinActivitiesRp _rtn = await _Task_Activities;
                    if (_rtn.wData != null) {
                        CheckinList = _rtn.wData.ToList();
                    }

                    GetAgentCheckinActivitiesDtlRp _rtn2 = await _Task_ActivitiesDtl;
                    if (_rtn2.wData != null) {
                        CheckinDtlList = _rtn2.wData.ToList();
                    }
                    //Get In

                    InDetailList = GetDetailList("IN");
                    OutDetailList = GetDetailList("OUT");

                    wOnSiteCount = "(" + InDetailList.Count + ")";
                    wOutSiteCount = "(" + OutDetailList.Count + ")";

                } catch (Exception ex) {
                    ShowMessage(DialogType.Error, ex.Message);
                } finally {
                    IsBusy = false;
                }

            }
        }

        public List<DetailList> GetDetailList(string Type) {
            List<DetailList> rst = new List<DetailList>();
            List<SUNCRM_GetAgentCheckinActivitiesResult> checkLst = new List<SUNCRM_GetAgentCheckinActivitiesResult>();


            if (Type == "IN") {
                checkLst = CheckinList.Where(x => x.wEndTime.Equals(null)).ToList();

            } else {
                checkLst = CheckinList.Where(x => x.wEndTime != null).ToList();
            }



            foreach (SUNCRM_GetAgentCheckinActivitiesResult checkitem in checkLst.OrderByDescending(x => x.wStartTime)) {
                List<SUNCRM_GetAgentCheckinActivitiesDtlResult> checkDtlLst = new List<BaseService.SUNCRM_GetAgentCheckinActivitiesDtlResult>();
                checkDtlLst = CheckinDtlList.Where(x => x.wRollTranNo.Equals(checkitem.wTranNo)).ToList();
                //checkDtlLst = CheckinDtlList.ToList();
                List<PathList> pthlst = new List<PathList>();
                //"/RollsMary.Share;Component/Resources/images/icoSave.png"
                string imagePath = "/RollsMary.Share;Component/Resources/images/CRMBarImage/";
                string pointImage = "icn-details-blue-point@2x.png";
                string pathImage = "icn-details-blue-Line.png";
                string InActionImage = "fill-2@2x.png";
                string OutActionImage = "fill-1@2x.png";

                for (int i = 0; i < checkDtlLst.Count(); i++) {

                    string curDate = checkDtlLst[i].wDate.ToString(ConstantString.STR_DATE_MONTHDAY);
                    string LastDate = "";
                    if (i > 0) {
                        pthlst.Add(new PathList() {
                            wActionImage = "",
                            wDate = "",
                            wPathImage = imagePath + pathImage,
                            wPathImageHeight = 15,
                            wRemark = "",
                            wTime = ""


                        });
                    }

                    pthlst.Add(new PathList() {
                        wActionImage = checkDtlLst[i].wAction.ToUpper() == "IN" ? imagePath + InActionImage : imagePath + OutActionImage,
                        wDate = curDate == LastDate ? "" : curDate,
                        wPathImage = imagePath + pointImage,
                        wPathImageHeight = 15,
                        wRemark = checkDtlLst[i].wRemark,
                        wTime = checkDtlLst[i].wTime.ToString()

                    });

                    LastDate = curDate;
                }

                //
                rst.Add(new DetailList() {
                    wAgentType = checkitem.wAgentType == "GAMBLERS" ? Lang.txtPlayer : Lang.wAgent,
                    wCapitalAmt = checkitem.wCapital,
                    //wCapitalImage = "",
                    wCompCName = checkitem.wCompCName,
                    wCurrCode = checkitem.wCurrCode,
                    //wCurrCodeImage = "",
                    wCustCName = checkitem.wCustCName,
                    wDay = Convert.ToInt32((DateTime.Now - checkitem.wStartTime.Value).TotalDays),
                    wEndDate = checkitem.wEndTime != null ? checkitem.wEndTime.Value.ToString(ConstantString.STR_DATE) : "-",
                    wStartDate = checkitem.wStartTime != null ? checkitem.wStartTime.Value.ToString(ConstantString.STR_DATE) : "-",
                    wEndTime = checkitem.wEndTime != null ? checkitem.wEndTime.Value.ToString(ConstantString.STR_DATE_HOURMIN) : "",
                    wStartTime = checkitem.wStartTime != null ? checkitem.wStartTime.Value.ToString(ConstantString.STR_DATE_HOURMIN) : "",
                    wRolling = checkitem.wRolling ?? 0,
                    //wRollingImage = "",
                    wWinLoss = checkitem.wWinLoss ?? 0,
                    wWinLossImage = GetWinLossImage(checkitem.wWinLoss ?? 0),
                    PathList = pthlst
                });

            }

            return rst;
        }

        /// <summary>
        /// CRM Bar CRM曲尺預設資料保密，List有多個，只要填寫一次，所以要更新其他的Authorized
        /// </summary>
        /// <param name="pAuthorized"></param>
        public void UpdateAuthorized(AuthorizedModel pAuthorized) {
            __Authorized = pAuthorized;
        }

        private string GetWinLossImage(decimal pWinLoss) {
            if (pWinLoss > 0) {
                return "icn-up-green@2x";
            } else if (pWinLoss < 0) {
                return "icn-down-red@2x.png";
            } else {
                return string.Empty;
            }


        }

        void __UcSubHeaderInVM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "IsShowSub":
                    //        break;
                    //    default:
                    //        break;
                    //}
                    Check_Detail("SHOWIN");
                    break;
            }
        }

        void __UcSubHeaderOutVM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "IsShowSub":
                    Check_Detail("SHOWOUT");
                    break;
            }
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
        #endregion public functions

        #region private functions

        private void Check_Detail(string DetailTitle) {
            switch (DetailTitle) {
                // 個人資料
                case "SHOWSUB":
                    AuthorizedModel _Authorized = __Authorized;
                    string _crmBarFunctionCd = "CRMBAR_CHECKIN";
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
                case "SHOWSUB":
                case "CRMBAR_CHECKIN":
                    IsShowSub = !IsShowSub;
                    if (IsShowSub) {
                        LoadAgentCheckInActivities(wAgentCodeIn);
                    }
                    break;
                case "SHOWIN":
                    IsShowIn = !IsShowIn;
                    break;
                case "SHOWOUT":
                    IsShowOut = !IsShowOut;
                    break;

            }
        }

        #endregion private functions
    }





    public class DetailList {
        public string wStartDate { get; set; }
        public string wEndDate { get; set; }
        public string wStartTime { get; set; }
        public string wEndTime { get; set; }
        public string wCurrCodeImage { get; set; }
        public string wCurrCode { get; set; }
        public string wWinLossImage { get; set; }
        public decimal wWinLoss { get; set; }
        public string wRollingImage { get; set; }
        public decimal wRolling { get; set; }
        public string wCapitalImage { get; set; }
        public decimal wCapitalAmt { get; set; }
        public string wCompCName { get; set; }
        public int wDay { get; set; }
        public string wAgentType { get; set; }
        public string wCustCName { get; set; }

        public List<PathList> PathList { get; set; }




    }

    public class PathList {
        public string wDate { get; set; }
        public string wPathImage { get; set; }

        public decimal wPathImageHeight { get; set; }
        public string wTime { get; set; }
        public string wActionImage { get; set; }

        public string wRemark { get; set; }
    }


}
