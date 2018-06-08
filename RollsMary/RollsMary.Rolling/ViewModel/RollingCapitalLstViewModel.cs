
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Rolling.RollingService;
using RollsMary.Rolling.Service;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System.Collections.ObjectModel;
using System.Linq;

namespace RollsMary.Rolling.ViewModel {
    public class RollingCapitalLstViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (_UcPagerVM != null) {
                _UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
                _UcPagerVM.Cleanup();
            }
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<RollingCapitalLstViewModel>(TypeKey);
        }


        private RollingRepository _repository = new RollingRepository();

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.COUNTERROLLING;
            //@@ModuleTitle = Lang.txtContactRecord;

            TitleName = Lang.txtDetail;
            base.Set_ViewModel();
        }

        public override void Preload() {
            Set_CommandEnable(CommandLst.SaveCommand, false);
            Set_CommandEnable(CommandLst.SearchCommand, false);
            Set_CommandEnable(CommandLst.ResetCommand, false);
            _UcPagerVM.PageNum = 1;
            base.Preload();
        }

        //public override void Run_ListViewExportCommand(object pListView) {
        //    base.Base_ListViewExport<GetCounterRollingPrincipalDtlResult>(pListView);
        //}

        #region Data Binding

        private ObservableCollection<GetCounterRollingPrincipalDtlResult> _RollingCapitalData;
        public ObservableCollection<GetCounterRollingPrincipalDtlResult> RollingCapitalData { get { return _RollingCapitalData; } set { Set(() => RollingCapitalData, ref _RollingCapitalData, value); } }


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
        private async void Load_CounterRollingPrincipal(string pTranNo, int pPageNum, int pPageSize, char pIsOffline = 'N') {
            IsBusy = true;
            try {
                GetCounterRollingPrincipalDtlRp _u = await _repository.GetCounterRollingPrincipalDtl(new GetCounterRollingPrincipalDtlRt() { pTranNo = pTranNo, bPageNum = pPageNum, bPageSize = pPageSize, bIsOffline = pIsOffline == 'Y' });

                if (_u.wRecordCount > 0 && _u.msg == "OK") {
                    RollingCapitalData = new ObservableCollection<GetCounterRollingPrincipalDtlResult>(_u.wLst);
                    _UcPagerVM.RecordCount = RollingCapitalData.Count();
                } else {
                    RollingCapitalData = null;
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
                    Load_CounterRollingPrincipal(((RollingTranModel)ParamIn).wTranNo, _UcPagerVM.PageNum, _UcPagerVM.PageSize, ((RollingTranModel)ParamIn).wIsOfflineData);
                    break;
            }
        }

        #endregion



    }

}