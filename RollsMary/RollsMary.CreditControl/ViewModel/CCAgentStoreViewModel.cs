using RollsMary.CreditControl.CreditControlService;
using RollsMary.CreditControl.Model;
using RollsMary.CreditControl.Service;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System.Collections.ObjectModel;

namespace RollsMary.CreditControl.ViewModel {
    public class CCAgentStoreViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<CCAgentStoreViewModel>(TypeKey);
        }

        private CreditControlRepository _repository = new CreditControlRepository();

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.CREDITCONTROL_STORE;
            ModuleTitle = Lang.txtDetailInfo;

            TitleName = Lang.txtDetailInfo;
            base.Set_ViewModel();
        }

        public override void Preload() {
            Load_StoreData(((AgentCreditControlModel)ParamIn).bAgentCodeIn, ((AgentCreditControlModel)ParamIn).pIncludeSubsidiary);
            base.Preload();
        }

        #region Data Binding

        private ObservableCollection<GetCreditControlAgentStoreResult> _StoreData;
        public ObservableCollection<GetCreditControlAgentStoreResult> StoreData { get { return _StoreData; } set { Set(() => StoreData, ref _StoreData, value); } }

        #endregion

        #region Function

        private async void Load_StoreData(string pAgentCodeIn, char pIncludeSubsidiary) {
            IsBusy = true;
            try {
                GetCreditControlAgentStoreRp _u = await _repository.GetCreditControlAgentStoreAsync(new GetCreditControlAgentIOUOutstandingRt { pAgentCodeIn = pAgentCodeIn, pIncludeSubsidiary = pIncludeSubsidiary });

                if (_u.wRecordCount > 0) {
                    StoreData = new ObservableCollection<GetCreditControlAgentStoreResult>(_u.wLst);
                } else {
                    StoreData = null;
                }
            } finally {
                IsBusy = false;
            }
        }

        #endregion


    }

}