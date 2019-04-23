using RollsMary.CreditControl.CreditControlService;
using RollsMary.CreditControl.Model;
using RollsMary.CreditControl.Service;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System.Collections.ObjectModel;

namespace RollsMary.CreditControl.ViewModel {
    public class CCAgentIOUArViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<CCAgentIOUArViewModel>(TypeKey);
        }

        private CreditControlRepository _repository = new CreditControlRepository();

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.CREDITCONTROL_IOUAR;
            ModuleTitle = Lang.txtArrearageAmount;

            TitleName = Lang.txtArrearageAmount;
            base.Set_ViewModel();
        }

        public override void Preload() {
            Load_Outstanding(((AgentCreditControlModel)ParamIn).bAgentCodeIn);

            base.Preload();
        }

        #region Data Binding

        private string __HeaderText = Lang.txtArrearageAmount;

        public string HeaderText { get { return __HeaderText; } set { Set(() => HeaderText, ref __HeaderText, value); } }

        private ObservableCollection<object> _OutstandingData;
        public ObservableCollection<object> OutstandingData { get { return _OutstandingData; } set { Set(() => OutstandingData, ref _OutstandingData, value); } }

        #endregion

        private async void Load_Outstanding(string pAgentCodeIn) {
            IsBusy = true;
            try {
                GetBFTranOutstanding_ByAgentCodeInRp _u = await _repository.GetBFTranOutstanding_ByAgentCodeInAsync(new GetBFTranOutstanding_ByAgentCodeInRt() {
                    pAgentCodeIn = pAgentCodeIn,
                    bPageNum = 1,
                    bPageSize = -1
                });

                if (_u.wRecordCount > 0) {
                    OutstandingData = new ObservableCollection<object>(_u.wLst);
                } else {
                    OutstandingData = null;
                }
            } finally {
                IsBusy = false;
            }
        }



    }
}
