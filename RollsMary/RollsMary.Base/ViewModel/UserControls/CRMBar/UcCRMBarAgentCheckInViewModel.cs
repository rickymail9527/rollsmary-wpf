using GalaSoft.MvvmLight.Command;
using RollsMary.Base.BaseService;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Linq;
namespace RollsMary.Base.ViewModel.UserControls.CRMBar {
    public class UcCRMBarAgentCheckInViewModel : ViewModelBase {

        public override void Cleanup() {

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcCRMBarAgentCheckInViewModel>(TypeKey);
        }

        #region private properties
        //private string __wAuthCName = "";
        //private string __wAgentCodeIn = "";
        //private string __wAuthAgentCodeIn = null;

        private Service.BaseRepository __repository = new Service.BaseRepository();
        public UcCRMBarAgentCheckInViewModel() {
            NextTabCommand = new RelayCommand(OnNextTabCommand);
            PreTabCommand = new RelayCommand(OnPreTabCommand);
        }
        #endregion private properties

        #region commands


        #endregion commands

        #region getters and setters
        public RelayCommand NextTabCommand { get; private set; }
        public RelayCommand PreTabCommand { get; private set; }


        private List<SUNCRM_GetAgentCheckInResult> __AgentCheckInLst;
        public List<SUNCRM_GetAgentCheckInResult> AgentCheckInLst {
            get { return __AgentCheckInLst; }
            set {
                Set(() => AgentCheckInLst, ref __AgentCheckInLst, value);
            }
        }

        private List<SUNCRM_GetAgentCheckIn_tagsResult> __AgentCheckIn_tagsLst;
        public List<SUNCRM_GetAgentCheckIn_tagsResult> AgentCheckIn_tagsLst {
            get { return __AgentCheckIn_tagsLst; }
            set {
                Set(() => AgentCheckIn_tagsLst, ref __AgentCheckIn_tagsLst, value);
            }
        }

        private string __wTitle;
        public string wTitle {
            get { return __wTitle; }
            set {
                Set(() => wTitle, ref __wTitle, value);
            }
        }

        private string __wTextColor;
        public string wTextColor {
            get { return __wTextColor; }
            set {
                Set(() => wTextColor, ref __wTextColor, value);
            }
        }


        private string __wBGColor;
        public string wBGColor {
            get { return __wBGColor; }
            set {
                Set(() => wBGColor, ref __wBGColor, value);
            }
        }

        private string __wTabName;
        public string wTabName {
            get { return __wTabName; }
            set {
                Set(() => wTabName, ref __wTabName, value);
            }
        }

        private string __wAmount;
        public string wAmount {
            get { return __wAmount; }
            set {
                Set(() => wAmount, ref __wAmount, value);
            }
        }



        private int __Index = 0;
        public int Index {
            get { return __Index; }
            set {
                Set(() => Index, ref __Index, value);
                LoadTab();
            }
        }

        private int __MaxIndex = 3;
        public int MaxIndex {
            get { return __MaxIndex; }
            set {
                Set(() => MaxIndex, ref __MaxIndex, value);
            }
        }
        #endregion

        #region public functions
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = "UCAGENTAUTH";
        }

        public void LoadTab() {
            if (AgentCheckInLst.Count > 0) {
                switch (Index) {
                    case 0:
                        wTabName = Lang.txtAvgCheckinStayInDays;
                        wAmount = (AgentCheckInLst.FirstOrDefault().wAvgCheckinStayInDays ?? 0).ToString();
                        break;
                    case 1:

                        wTabName = Lang.txtAvgCheckinAmountHKD;
                        wAmount = (AgentCheckInLst.FirstOrDefault().wAvgCheckinAmountHKD ?? 0).ToString(ConstantString.STR_AMT_FORMAT_TWO);
                        break;
                    case 2:

                        wTabName = Lang.txtCheckinCnt;
                        wAmount = (AgentCheckInLst.FirstOrDefault().wCheckinCnt ?? 0).ToString();
                        break;
                }
            }
        }
        #endregion public functions

        #region private functions




        private void OnNextTabCommand() {
            if (AgentCheckInLst != null) {
                if (Index + 1 <= MaxIndex - 1) {
                    Index = Index + 1;
                }
            }
        }

        private void OnPreTabCommand() {
            if (AgentCheckInLst != null) {
                if (Index - 1 >= 0) {
                    Index = Index - 1;
                }
            }
        }

        #endregion private functions
    }
}
