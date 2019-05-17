using RollsMary.Base.ViewModel.UserControls;
using RollsMary.CreditControl.CreditControlService;
using RollsMary.CreditControl.Service;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System.Collections.ObjectModel;
using System.Linq;

namespace RollsMary.CreditControl.ViewModel {
    public class CCAgentCreditViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (_UcPagerVM != null) {
                _UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
                _UcPagerVM.Cleanup();
            }
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<CCAgentCreditViewModel>(TypeKey);
        }

        private CreditControlRepository _repository = new CreditControlRepository();

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.CREDITCONTROL_CREDIT;
            ModuleTitle = Lang.txtContactRecord;

            TitleName = Lang.txtContactRecord;
            base.Set_ViewModel();
        }

        public override void Preload() {
            SelectedLocationGrp = "";
            base.Preload();
        }

        #region Data Binding

        private ObservableCollection<GetCreditControl_AgentCreditResult> _CreditData;
        public ObservableCollection<GetCreditControl_AgentCreditResult> CreditData { get { return _CreditData; } set { Set(() => CreditData, ref _CreditData, value); } }

        private string _SelectedLocationGrp;
        public string SelectedLocationGrp {
            get { return _SelectedLocationGrp; }
            set {
                Set(() => SelectedLocationGrp, ref _SelectedLocationGrp, value);
                _UcPagerVM.PageNum = 1;
            }
        }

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

        private async void Load_Credit(string pAgentCodeIn, string pLocationGrp, char pStatus, int pPageNum, int pPageSize) {
            IsBusy = true;
            try {
                GetCreditControl_AgentCreditRp _u = await _repository.GetCreditControl_AgentCreditAsync(new GetCreditControl_AgentCreditRt() {
                    pAgentCodeIn = pAgentCodeIn,
                    pLocationGrp = pLocationGrp,
                    pStatus = pStatus,
                    bPageNum = pPageNum,
                    bPageSize = pPageSize
                });

                if (_u.wRecordCount > 0) {
                    CreditData = new ObservableCollection<GetCreditControl_AgentCreditResult>(_u.wLst);
                    _UcPagerVM.RecordCount = CreditData.Select(s => s.wCnt).FirstOrDefault() ?? 0;
                } else {
                    CreditData = null;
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
                    Load_Credit(((Model.AgentCreditControlModel)ParamIn).bAgentCodeIn, SelectedLocationGrp, ((Model.AgentCreditControlModel)ParamIn).wStatus, _UcPagerVM.PageNum, _UcPagerVM.PageSize);
                    break;
            }
        }

        #endregion



    }

}