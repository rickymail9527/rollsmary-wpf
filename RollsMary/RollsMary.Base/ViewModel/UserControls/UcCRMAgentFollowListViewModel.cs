using RollsMary.Base.Service;
using RollsMary.Share.Resources;

namespace RollsMary.Base.ViewModel.UserControls {

    public class UcCRMAgentFollowListViewModel : ViewModelBase {
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcCRMAgentFollowListViewModel>(TypeKey);
        }

        private BaseRepository __repository = new BaseRepository();
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            //FunctionCd = ViewModelCode.UcCRMCustWLResult;
            ModuleTitle = "Uc CRM Agent Follow List";
            this.TitleName = Lang.txtCRMFollowList;
        }

        public UcCRMAgentFollowListViewModel() {
            //HideColumns = LoginInfo.wLineGrp == "" ? "1,2" : "3,4";
        }

        #region Data Binding
        private string _wAgentCodeIn;

        public string wAgentCodeIn {
            get { return _wAgentCodeIn; }
            set {
                Set(() => wAgentCodeIn, ref _wAgentCodeIn, value);
                Load_AgentFollowListData();
            }
        }

        //private ObservableCollection<GetAgentRollRankResult> __AgentRollRankDataList;
        //public ObservableCollection<GetAgentRollRankResult> AgentRollRankDataList {
        //    get { return __AgentRollRankDataList; }
        //    set {
        //        if (AgentRollRankDataList == value) return;
        //        Set(() => AgentRollRankDataList, ref __AgentRollRankDataList, value);
        //    }
        //}

        //private GetAgentRollRankResult __AgentRollRankData = new GetAgentRollRankResult();

        //public GetAgentRollRankResult AgentRollRankData {
        //    get {
        //        if (__AgentRollRankData == null)
        //            __AgentRollRankData = new GetAgentRollRankResult();

        //        return __AgentRollRankData;
        //    }
        //    set {
        //        if (AgentRollRankData == value) return;
        //        Set(() => AgentRollRankData, ref __AgentRollRankData, value);
        //    }
        //}
        #endregion

        #region Function
        private async void Load_AgentFollowListData() {
            //if (!string.IsNullOrEmpty(wAgentCodeIn)) {
            //    GetAgentRollRankRp _u = await __repository.GetAgentRollRankAsync(
            //        new GetAgentRollRankRt() {
            //            pAgentCodeIn = wAgentCodeIn,
            //            pEndYear = LoginInfo.wYearMth.Substring(0, 4),
            //            pEndMonth = LoginInfo.wYearMth.Substring(4, 2),
            //            pNumOfMonth = Convert.ToInt32(wNumOfMonth)
            //        });

            //    if (_u.wRecordCount > 0) {
            //        AgentRollRankDataList = new ObservableCollection<GetAgentRollRankResult>(_u.wLst);
            //        AgentRollRankData = AgentRollRankDataList.FirstOrDefault();
            //        wStayTimeStr = ((int)AgentRollRankData.wAvgStayTimeInt / (60 * 24)) + "d "
            //            + ((int)(AgentRollRankData.wAvgStayTimeInt % (60 * 24)) / 60) + "h "
            //            + ((int)AgentRollRankData.wAvgStayTimeInt % 60) + "m";
            //    } else {
            //        AgentRollRankDataList = null;
            //    }
            //} else {
            //    AgentRollRankDataList = null;
            //}
        }
        #endregion


    }
}