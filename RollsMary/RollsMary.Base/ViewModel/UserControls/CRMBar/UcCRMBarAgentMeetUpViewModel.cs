using GalaSoft.MvvmLight.Command;
using RollsMary.Base.BaseService;
using RollsMary.Base.Model;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.Base.ViewModel.UserControls.CRMBar {
    public class UcCRMBarAgentMeetUpViewModel : ViewModelBase {

        public override void Cleanup() {

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcCRMBarAgentMeetUpViewModel>(TypeKey);
        }

        #region private properties

        private Service.BaseRepository __repository = new Service.BaseRepository();
        private AuthorizedModel __Authorized = null;
        public RelayCommand<object> ShowDtl_Command { get; private set; }
        public RelayCommand<object> SwitchFilter_Command { get; private set; }

        #endregion private properties
        public UcCRMBarAgentMeetUpViewModel() {
            ShowDtl_Command = new RelayCommand<object>((param) => Check_Detail(param as string));
            SwitchFilter_Command = new RelayCommand<object>((param) => SwitchFilter(param as string));

            wTitle = Lang.txtAgentMeetUp;
            wTitleImage = "/RollsMary.Share;Component/Resources/images/CRMBarImage/icn-phone@2x.png";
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

        private List<MeetUpItem> __MeetUpItemList;
        public List<MeetUpItem> MeetUpItemList {
            get { return __MeetUpItemList; }
            set {
                Set(() => MeetUpItemList, ref __MeetUpItemList, value);
            }
        }

        private List<MeetUpItem> __MeetUpItemListTmp;
        public List<MeetUpItem> MeetUpItemListTmp {
            get { return __MeetUpItemListTmp; }
            set {
                Set(() => MeetUpItemListTmp, ref __MeetUpItemListTmp, value);
            }
        }

        private bool __IsShowTab = false;
        public bool IsShowTab { get { return __IsShowTab; } set { Set(() => IsShowTab, ref __IsShowTab, value); } }

        private bool __IsShowDtl = false;
        public bool IsShowDtl { get { return __IsShowDtl; } set { Set(() => IsShowDtl, ref __IsShowDtl, value); } }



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
                    string _crmBarFunctionCd = "CRMBAR_MEETUP";
                    Check_ActionCodeProcess("VIEW", null, _crmBarFunctionCd, _Authorized);
                    break;
                default:
                    Show_Detail(DetailTitle);
                    break;
            }
        }

        private void Show_Detail(string DetailTitle) {


            switch (DetailTitle) {

                case "SHOWTAB":
                case "CRMBAR_MEETUP":
                    IsShowTab = !IsShowTab;
                    if (IsShowTab) {
                        GetAgentMeetUp(wAgentCodeIn);
                    }
                    break;

                case "SHOWDTL":
                    IsShowDtl = !IsShowDtl;

                    break;



            }
        }

        private void SwitchFilter(string pType) {
            MeetUpItemList = MeetUpItemListTmp.Where(x => x.wType.Equals(pType)).ToList();
        }

        public async void GetAgentMeetUp(string pAgentCodeIn) {
            if (wAgentCodeIn != pAgentCodeIn)
                wAgentCodeIn = pAgentCodeIn;

            if (IsShowTab) {
                IsBusy = true;
                List<MeetUpItem> rst = new List<MeetUpItem>();
                GetAgentCRMBarByKeyRt _rt = new GetAgentCRMBarByKeyRt() {
                    AgentCodeIn = pAgentCodeIn
                };

                try {

                    var _Task_MeetUp = __repository.GetAgentMeetUpV2Async(_rt);

                    GetAgentMeetUpV2Rp _rtn = await _Task_MeetUp;


                    foreach (SUNCRM_GetAgentMeetUpV2Result item in _rtn.wData.Where(q => q.wType != "MD_CONTACT").OrderBy(o => o.wType).OrderByDescending(o => o.wUpdDt)) {
                        rst.Add(new MeetUpItem() {
                            RowID = item.RowID,
                            wCategory = item.wCategory,
                            wType = item.wType,
                            wTypeName = AgentMeetUpTypeLst.Options.Where(x => x.Key.Equals(item.wType)).Select(x => x.Title).FirstOrDefault() ?? "",
                            wStatus = item.wType == "COMP" ? AgentMeetUpStatusLst.Options.Where(x => x.Key.Equals(item.wStatus.ToString())).Select(x => x.Title).FirstOrDefault() : "",
                            wStatusColor = item.wType == "COMP" ? AgentMeetUpStatusLst.Options.Where(x => x.Key.Equals(item.wStatus.ToString())).Select(x => x.wDescr).FirstOrDefault() : "",
                            wSubjectImagePath = GetSubjectImage(item.wType),
                            wUpdByName = item.wUpdByName,
                            wUpdDt = item.wUpdDt,
                            wRemark = item.wRemark,
                            wSubCategory = item.wSubCategory,
                            wShowOther = true,
                            wShowFollow = false,
                            wShowOnSite = false

                        });
                    }

                    foreach (SUNCRM_GetAgentMeetUpV2Result item in _rtn.wData.Where(q => q.wType == "MD_CONTACT").OrderByDescending(o => o.wUpdDt)) {
                        if (rst.Where(q => q.RowID == item.RowID).Count() == 0) {
                            rst.Add(new MeetUpItem() {
                                RowID = item.RowID,
                                wCategory = item.wCategory,
                                wType = item.wType,
                                wTypeName = AgentMeetUpTypeLst.Options.Where(x => x.Key.Equals(item.wType)).Select(x => x.Title).FirstOrDefault() ?? "",
                                wStatus = item.wType == "COMP" ? AgentMeetUpStatusLst.Options.Where(x => x.Key.Equals(item.wStatus.ToString())).Select(x => x.Title).FirstOrDefault() : "",
                                wStatusColor = item.wType == "COMP" ? AgentMeetUpStatusLst.Options.Where(x => x.Key.Equals(item.wStatus.ToString())).Select(x => x.wDescr).FirstOrDefault() : "",
                                wSubjectImagePath = GetSubjectImage(item.wType),
                                wUpdByName = item.wUpdByName,
                                wFollowByName = item.wFollowByName,
                                wUpdDt = item.wUpdDt,
                                wRemark = item.wRemark,
                                wFollowRemark = item.wContactRemark,
                                wOnSiteRemark = item.wOnSiteRemark,
                                wSubCategory = item.wSubCategory,
                                wShowOther = false,
                                wShowFollow = string.IsNullOrEmpty(item.wFollowByName) ? false : true,
                                wShowOnSite = string.IsNullOrEmpty(item.wUpdByName) ? false : true

                            });
                        }

                        if (rst.Where(q => q.RowID == item.RowID).Count() > 0 && item.wMDContactValue == "Y") {

                            MeetUpItem _tmpitem = rst.Where(q => q.RowID == item.RowID).FirstOrDefault();
                            if (_tmpitem.wFollowOptionLst == null) {
                                _tmpitem.wFollowOptionLst = new Dictionary<string, string>();
                            }

                            if (_tmpitem.wFollowOptionLst.ContainsKey(item.wMDContactCategory)) {
                                _tmpitem.wFollowOptionLst[item.wMDContactCategory] = _tmpitem.wFollowOptionLst[item.wMDContactCategory] + "," + item.wMDContactOptionName;
                            } else {
                                _tmpitem.wFollowOptionLst.Add(item.wMDContactCategory, item.wMDContactOptionName);
                            }

                            _tmpitem.wFollowOption = "";

                            foreach (var Optitem in _tmpitem.wFollowOptionLst) {
                                _tmpitem.wFollowOption =
                                    _tmpitem.wFollowOption +
                                    (string.IsNullOrEmpty(_tmpitem.wFollowOption) ? "" : Environment.NewLine) + " - " +
                                    (MDContactCategoryLst.Options.Where(x => x.Key.Equals(Optitem.Key)).Select(x => x.Title).FirstOrDefault() ?? "") + " : " +
                                    Optitem.Value;
                            }

                        }

                    }


                    //MeetUpItemList = rst;
                    MeetUpItemListTmp = rst;
                    SwitchFilter("MD_CONTACT");
                } catch (Exception ex) {
                    ShowMessage(DialogType.Error, ex.Message);
                } finally {
                    IsBusy = false;
                }
            }
        }

        private string GetSubjectImage(string pCategory) {
            string imagePath = "/RollsMary.Share;Component/Resources/images/CRMBarImage/";
            string image = "";
            switch (pCategory) {
                //case "MD_FLOOR":
                //    image = "page-1.png";
                //    break;
                case "MD_CONTACT":
                    image = "page-1.png";
                    break;
                case "COLD_CALL":
                    image = "phone.png";
                    break;
                case "COMP":
                    image = "combined-bag.png";
                    break;
            }

            return imagePath + image;
        }
    }



    #endregion private functions

}
public class MeetUpItem {
    public long? RowID { get; set; }
    public DateTime? wUpdDt { get; set; }
    public string wType { get; set; }
    public string wTypeName { get; set; }
    public string wSubjectImagePath { get; set; }
    public string wCategory { get; set; }
    public string wSubCategory { get; set; }
    public string wStatus { get; set; }
    public string wStatusColor { get; set; }
    public string wUpdByName { get; set; }
    public string wFollowByName { get; set; }
    public bool wShowOther { get; set; }
    public bool wShowOnSite { get; set; }
    public bool wShowFollow { get; set; }
    public string wRemark { get; set; }
    public string wOnSiteRemark { get; set; }
    public string wFollowRemark { get; set; }
    public string wFollowOption { get; set; }
    public Dictionary<string, string> wFollowOptionLst { get; set; }
    public string wCategoryName {
        get {
            return string.IsNullOrEmpty(wSubCategory) ? wCategory : wCategory + " - " + wSubCategory;
        }
    }
}



