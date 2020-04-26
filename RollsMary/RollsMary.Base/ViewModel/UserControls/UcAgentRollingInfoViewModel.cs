using RollsMary.Base.BaseService;
using RollsMary.Base.Service;
using RollsMary.Share.Global;
using System.Collections.ObjectModel;
using System.Linq;

namespace RollsMary.Base.ViewModel.UserControls {
    public class UcAgentRollingInfoViewModel : ViewModelBase {
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcAgentRollingInfoViewModel>(TypeKey);
        }

        private BaseRepository __repository = new BaseRepository();

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = "UCAGENTROLLINGINFO";
            ModuleTitle = "Uc Agent Rolling Info";
        }

        public UcAgentRollingInfoViewModel() {
            HideColumns = LoginInfo.wLineGrp == "" ? "1,2" : "3,4";
        }

        #region Data Binding
        private string _wAgentCodeIn;
        private string _wCardCode;
        private decimal _wRollTranRolling;

        public string wAgentCodeIn {
            get { return _wAgentCodeIn; }
            set {
                Set(() => wAgentCodeIn, ref _wAgentCodeIn, value);
                Load_AgentRollingInfo(Share.Global.LoginInfo.wCompNo, Share.Global.LoginInfo.wCageCodeIn, wAgentCodeIn, wCardCode);
            }
        }

        public string wCardCode {
            get { return _wCardCode; }
            set { Set(() => wCardCode, ref _wCardCode, value); }
        }
        public decimal wRollTranRolling {
            get { return _wRollTranRolling; }
            set { Set(() => wRollTranRolling, ref _wRollTranRolling, value); }
        }

        private string __HideColumns = "30";

        public string HideColumns { get { return __HideColumns; } set { Set(() => HideColumns, ref __HideColumns, value); } }

        private ObservableCollection<GetAgentInfoForRollingResult> _AgentRollingInfoData;
        public ObservableCollection<GetAgentInfoForRollingResult> AgentRollingInfoData {
            get { return _AgentRollingInfoData; }
            set {
                if (AgentRollingInfoData == value) return;
                Set(() => AgentRollingInfoData, ref _AgentRollingInfoData, value);
            }
        }

        private ObservableCollection<GetAgentInfoForRollingResult> _AgentRollingInfoDataByCurrCode;
        public ObservableCollection<GetAgentInfoForRollingResult> AgentRollingInfoDataByCurrCode {
            get { return _AgentRollingInfoDataByCurrCode; }
            set {
                if (AgentRollingInfoDataByCurrCode == value) return;
                Set(() => AgentRollingInfoDataByCurrCode, ref _AgentRollingInfoDataByCurrCode, value);
            }
        }

        #endregion

        #region Function
        private async void Load_AgentRollingInfo(int pCompNo, string pCageCodeIn, string pAgentCodeIn, string pCardCode) {
            if (!string.IsNullOrEmpty(pAgentCodeIn)) {
                GetAgentInfoForRollingUCRp _u = await __repository.GetAgentInfoForRollingUCAsync(new GetAgentInfoForRollingUCRt() { pCompNo = pCompNo, pCageCodeIn = pCageCodeIn, pAgentCodeIn = pAgentCodeIn, pCardCode = pCardCode });

                if (_u.wRecordCount > 0) {
                    AgentRollingInfoDataByCurrCode = new ObservableCollection<GetAgentInfoForRollingResult>(_u.wLst);
                    AgentRollingInfoData = new ObservableCollection<GetAgentInfoForRollingResult>(_u.wLst.Where(m => m.wCurrCode == "ALL"));
                    wRollTranRolling = _u.wLst[0].wRollTranRolling;
                } else {
                    AgentRollingInfoData = null;
                    wRollTranRolling = 0;
                }
            } else {
                AgentRollingInfoData = null;
                wRollTranRolling = 0;
            }
        }

        #endregion


    }
}