using RollsMary.Base.ViewModel.UserControls;
using RollsMary.CreditControl.CreditControlService;
using RollsMary.CreditControl.Model;
using RollsMary.CreditControl.Service;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System.Collections.ObjectModel;
using System.Linq;

namespace RollsMary.CreditControl.ViewModel {
    public class CCAgentContactHistoryViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (_UcPagerVM != null) {
                _UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
                _UcPagerVM.Cleanup();
            }
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<CCAgentContactHistoryViewModel>(TypeKey);
        }

        private CreditControlRepository _repository = new CreditControlRepository();

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.CREDITCONTROL_CONTACTHISTORY;
            ModuleTitle = Lang.txtContactRecord;

            TitleName = Lang.txtContactRecord;
            base.Set_ViewModel();
        }

        public override void Preload() {
            _UcPagerVM.PageNum = 1;
            base.Preload();
        }

        #region Data Binding

        private ObservableCollection<GetCreditControlAgentContactHistoryResult> _ContactHistoryData;
        public ObservableCollection<GetCreditControlAgentContactHistoryResult> ContactHistoryData { get { return _ContactHistoryData; } set { Set(() => ContactHistoryData, ref _ContactHistoryData, value); } }


        private UcPagerViewModel _UcPagerVM;

        public UcPagerViewModel UcPagerVM {
            get {
                if (_UcPagerVM == null) {
                    _UcPagerVM = new UcPagerViewModel();
                    _UcPagerVM.PropertyChanged += _UcPagerVM_PropertyChanged;
                }
                return _UcPagerVM;
            }
        }
        #endregion

        #region Function

        private async void Load_ContactHistory(string pAgentCodeIn, char pIncludeSubsidiary, int pPageNum, int pPageSize) {
            IsBusy = true;
            try {
                GetCreditControlAgentContactHistoryRp _u = await _repository.GetCreditControlAgentContactHistoryAsync(new GetCreditControlAgentContactHistoryRt() { pAgentCodeIn = pAgentCodeIn, pIncludeSubsidiary = pIncludeSubsidiary, pIsEnded = "", bPageNum = pPageNum, bPageSize = pPageSize });

                if (_u.wRecordCount > 0) {
                    ContactHistoryData = new ObservableCollection<GetCreditControlAgentContactHistoryResult>(_u.wLst);
                    _UcPagerVM.RecordCount = ContactHistoryData.Select(s => s.wCnt).FirstOrDefault() ?? 0;
                } else {
                    ContactHistoryData = null;
                    _UcPagerVM.RecordCount = 0;
                }
            } finally {
                IsBusy = false;
            }
        }

        void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                    Load_ContactHistory(ParamIn.bAgentCodeIn, ((AgentCreditControlModel)ParamIn).pIncludeSubsidiary, _UcPagerVM.PageNum, _UcPagerVM.PageSize);
                    break;
            }
        }

        #endregion


    }

}