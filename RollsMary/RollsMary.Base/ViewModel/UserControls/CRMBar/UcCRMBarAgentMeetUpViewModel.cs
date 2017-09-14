using GalaSoft.MvvmLight.Command;
using RollsMary.Base.BaseService;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;

namespace RollsMary.Base.ViewModel.UserControls.CRMBar {
    public class UcCRMBarAgentMeetUpViewModel : ViewModelBase {

        public override void Cleanup() {

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcCRMBarAgentMeetUpViewModel>(TypeKey);
        }

        #region private properties

        private Service.BaseRepository __repository = new Service.BaseRepository();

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
            FunctionCd = "UCAGENTAUTH";
        }

        #endregion public functions

        #region private functions


        private void Check_Detail(string DetailTitle) {


            switch (DetailTitle) {

                case "SHOWTAB":
                    IsShowTab = !IsShowTab;

                    break;

                case "SHOWDTL":
                    IsShowDtl = !IsShowDtl;

                    break;



            }
        }

        private void SwitchFilter(string pCategory) {
            MeetUpItemList = MeetUpItemListTmp.Where(x => x.wCategory.Equals(pCategory) || (pCategory == "MD_REP" && x.wCategory == "MD_FLOOR")).ToList();
        }

        public async void GetAgentMeetUp(string pAgentCodeIn) {
            List<MeetUpItem> rst = new List<MeetUpItem>();
            GetAgentCRMBarByKeyRt _rt = new GetAgentCRMBarByKeyRt() {
                AgentCodeIn = pAgentCodeIn
            };

            try {

                var _Task_MeetUp = __repository.GetAgentMeetUpAsync(_rt);
                var _Task_MeetUpDtl = __repository.GetAgentMeetUpDtlAsync(_rt);

                await Task.WhenAll(_Task_MeetUp, _Task_MeetUpDtl);

                GetAgentMeetUpRp _rtn = await _Task_MeetUp;
                GetAgentMeetUpDtlRp _rtn2 = await _Task_MeetUpDtl;


                foreach (SUNCRM_GetAgentMeetUpResult item in _rtn.wData) {
                    rst.Add(new MeetUpItem() {
                        RowID = item.RowID,
                        wCategory = item.wCategory,
                        wCrtDt = item.wCrtDt,
                        wStatus = item.wCategory == "COMP" ? "(" +
                            AgentMeetUpStatusLst.Options.Where(x => x.Key.Equals(item.wStatus)).FirstOrDefault().Title + ")" : "",
                        wSubject = item.wSubject,
                        wSubjectImagePath = GetSubjectImage(item.wCategory),
                        wUpdByName = item.wUpdByName,
                        wUpdDt = item.wUpdDt,
                        MeetUpDtlItemList = GetMeetUpDtlItemList(_rtn2.wData.Where(x => x.RowID.Equals(item.RowID)).ToList())
                    });
                }

                MeetUpItemList = rst;
                MeetUpItemListTmp = rst;
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, ex.Message);
            }
        }

        private string GetSubjectImage(string pCategory) {
            string imagePath = "/RollsMary.Share;Component/Resources/images/CRMBarImage/";
            string image = "";
            switch (pCategory) {
                //case "MD_FLOOR":
                //    image = "page-1.png";
                //    break;
                case "MD_REP":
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
        public List<MeetUpDtlItem> GetMeetUpDtlItemList(List<SUNCRM_GetAgentMeetUpDtlResult> pLst) {

            List<MeetUpDtlItem> rst = new List<MeetUpDtlItem>();
            foreach (SUNCRM_GetAgentMeetUpDtlResult item in pLst) {
                rst.Add(new MeetUpDtlItem() {
                    RowID = item.RowID,
                    wSubject = item.wSubject,
                    wCategory = item.wCategory,
                    wComment = item.wComment
                });
            }
            return rst;


        }
    }



    #endregion private functions

}
public class MeetUpItem {
    public long? RowID { get; set; }
    public DateTime? wCrtDt { get; set; }
    public DateTime? wUpdDt { get; set; }
    public string wSubjectImagePath { get; set; }
    public string wSubject { get; set; }
    public string wCategory { get; set; }
    public string wStatus { get; set; }
    public string wUpdByName { get; set; }
    public List<MeetUpDtlItem> MeetUpDtlItemList { get; set; }

}

public class MeetUpDtlItem {
    public long? RowID { get; set; }
    public string wCategory { get; set; }
    public string wSubject { get; set; }
    public string wComment { get; set; }

}



