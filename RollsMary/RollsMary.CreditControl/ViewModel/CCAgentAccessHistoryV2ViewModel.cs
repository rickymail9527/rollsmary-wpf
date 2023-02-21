using RollsMary.Base.ViewModel.UserControls;
using RollsMary.CreditControl.CreditControlService;
using RollsMary.CreditControl.Service;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System.Collections.ObjectModel;
using System.Linq;

namespace RollsMary.CreditControl.ViewModel {
    public class CCAgentAccessHistoryV2ViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (_UcPagerVM != null) {
                _UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
                _UcPagerVM.Cleanup();
            }
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<CCAgentAccessHistoryV2ViewModel>(TypeKey);
        }

        private CreditControlRepository _repository = new CreditControlRepository();

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.CREDITCONTROL_ASSESSHISTORY;
            ModuleTitle = Lang.txtAgentAssess;

            TitleName = Lang.txtAgentAssess;
            base.Set_ViewModel();
        }

        public override void Preload() {
            _UcPagerVM.PageNum = 1;
            base.Preload();
        }

        #region Data Binding

        private ObservableCollection<GetCreditControlAssessResult> _AssessHistoryData;
        public ObservableCollection<GetCreditControlAssessResult> AssessHistoryData { get { return _AssessHistoryData; } set { Set(() => AssessHistoryData, ref _AssessHistoryData, value); } }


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

        private async void Load_AssessHistory(string pAgentCodeIn, int pPageNum, int pPageSize) {
            IsBusy = true;
            try {
                GetCreditControlAssessRp _u = await _repository.GetCreditControlAssessAsync(new GetCreditControlAssessRt() { pAgentCodeIn = pAgentCodeIn, pDept = "", bPageNum = pPageNum, bPageSize = pPageSize });

                if (_u.wRecordCount > 0) {
                    AssessHistoryData = new ObservableCollection<GetCreditControlAssessResult>(_u.wLst);
                    _UcPagerVM.RecordCount = AssessHistoryData.Select(s => s.wCnt).FirstOrDefault() ?? 0;
                } else {
                    AssessHistoryData = null;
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
                    Load_AssessHistory(ParamIn.bAgentCodeIn, _UcPagerVM.PageNum, _UcPagerVM.PageSize);
                    break;
            }
        }

        #endregion

    }

}