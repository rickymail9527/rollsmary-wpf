using RollsMary.CreditControl.CreditControlService;
using RollsMary.CreditControl.Model;
using RollsMary.CreditControl.Service;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System.Collections.ObjectModel;

namespace RollsMary.CreditControl.ViewModel {
    public class CCAgentIOUReturnViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<CCAgentIOUReturnViewModel>(TypeKey);
        }

        private CreditControlRepository _repository = new CreditControlRepository();

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.CREDITCONTROL_IOURETURN;
            ModuleTitle = Lang.txtContactRecord;

            TitleName = Lang.txtContactRecord;
            base.Set_ViewModel();
        }

        public override void Preload() {
            Load_AgentIOUReturnData(((AgentCreditControlModel)ParamIn).bAgentCodeIn, ((AgentCreditControlModel)ParamIn).pIncludeSubsidiary);
            base.Preload();
        }

        #region Data Binding

        private ObservableCollection<GetCreditControlAgentIOUReturnResult> _AgentIOUReturnData;
        public ObservableCollection<GetCreditControlAgentIOUReturnResult> AgentIOUReturnData { get { return _AgentIOUReturnData; } set { Set(() => AgentIOUReturnData, ref _AgentIOUReturnData, value); } }

        #endregion

        #region Function

        private async void Load_AgentIOUReturnData(string pAgentCodeIn, char pIncludeSubsidiary) {
            IsBusy = true;
            try {
                GetCreditControlAgentIOUReturnRp _u = await _repository.GetCreditControlAgentIOUReturnAsync(new GetCreditControlAgentIOUOutstandingRt { pAgentCodeIn = pAgentCodeIn, pIncludeSubsidiary = pIncludeSubsidiary, bPageNum = 1, bPageSize = -1 });

                if (_u.wRecordCount > 0) {
                    AgentIOUReturnData = new ObservableCollection<GetCreditControlAgentIOUReturnResult>(_u.wLst);
                } else {
                    AgentIOUReturnData = null;
                }
            } finally {
                IsBusy = false;
            }
        }



        #endregion



    }

}