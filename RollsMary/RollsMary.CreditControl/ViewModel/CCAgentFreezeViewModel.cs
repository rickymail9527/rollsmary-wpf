using RollsMary.Base.ViewModel.UserControls;
using RollsMary.CreditControl.CreditControlService;
using RollsMary.CreditControl.Service;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System.Collections.ObjectModel;

namespace RollsMary.CreditControl.ViewModel {
    public class CCAgentFreezeViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (_UcPagerVM != null) {
                _UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
                _UcPagerVM.Cleanup();
            }
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<CCAgentFreezeViewModel>(TypeKey);
        }

        private CreditControlRepository _repository = new CreditControlRepository();

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.CREDITCONTROL_CREDIT;
            ModuleTitle = Lang.txtDetailInfo;

            TitleName = Lang.txtDetailInfo;
            base.Set_ViewModel();
        }

        public override void Preload() {
            _UcPagerVM.PageNum = 1;
            base.Preload();
        }

        #region Data Binding

        private ObservableCollection<GetCreditControl_FreezeResult> _FreezeData;
        public ObservableCollection<GetCreditControl_FreezeResult> FreezeData { get { return _FreezeData; } set { Set(() => FreezeData, ref _FreezeData, value); } }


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

        private async void Load_Freeze(string pAgentCodeIn, char pShowSubsidiary, char pIsFreezed, int pPageNum, int pPageSize) {
            IsBusy = true;
            try {
                GetCreditControl_FreezeRp _u = await _repository.GetCreditControl_FreezeAsync(new GetCreditControl_FreezeRt() {
                    pAgentCodeIn = pAgentCodeIn,
                    pIsFreezed = pIsFreezed,
                    pShowSubsidiary = pShowSubsidiary,
                    bPageNum = pPageNum,
                    bPageSize = pPageSize
                });

                if (_u.wRecordCount > 0) {
                    FreezeData = new ObservableCollection<GetCreditControl_FreezeResult>(_u.wLst);
                    //_UcPagerVM.RecordCount = FreezeData.Select(s => s.wCnt).FirstOrDefault() ?? 0;
                } else {
                    FreezeData = null;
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
                    Load_Freeze(((Model.AgentCreditControlModel)ParamIn).bAgentCodeIn, ((Model.AgentCreditControlModel)ParamIn).pIncludeSubsidiary, ((Model.AgentCreditControlModel)ParamIn).pIsFreezed, _UcPagerVM.PageNum, _UcPagerVM.PageSize);
                    break;
            }
        }

        #endregion


    }

}