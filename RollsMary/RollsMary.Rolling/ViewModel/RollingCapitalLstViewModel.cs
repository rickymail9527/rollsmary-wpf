
using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Rolling.RollingService;
using RollsMary.Rolling.Service;
using RollsMary.Rolling.View;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows.Input;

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

        private ObservableCollection<GetCounterRollingPrincipalDtlForRollingCentreResult> _RollingCentreCapitalData;
        public ObservableCollection<GetCounterRollingPrincipalDtlForRollingCentreResult> RollingCentreCapitalData { get { return _RollingCentreCapitalData; } set { Set(() => RollingCentreCapitalData, ref _RollingCentreCapitalData, value); } }

        private bool __isShowPrinciple = true;
        public bool IsShowPrinciple {
            get {
                return __isShowPrinciple;
            }
            set {
                Set(() => IsShowPrinciple, ref __isShowPrinciple, value);
            }
        }

        private string __headerText = Lang.txtDetail;
        public string HeaderText {
            get { return __headerText; }
            set {
                Set(() => HeaderText, ref __headerText, value);
            }
        }

        private ICommand __EditRollingCentreCommand;
        public ICommand EditRollingCentreCommand {
            get {
                if (__EditRollingCentreCommand == null) {
                    __EditRollingCentreCommand = new RelayCommand<object>((param) => OnEditRollingCentre(param));
                }
                return __EditRollingCentreCommand;
            }
        }
        #endregion

        #region Function
        private async void Load_CounterRollingPrincipal(string pTranNo, int pPageNum, int pPageSize) {
            IsBusy = true;
            try {
                GetCounterRollingPrincipalDtlRp _u = await _repository.GetCounterRollingPrincipalDtl(new GetCounterRollingPrincipalDtlRt() { pTranNo = pTranNo, bPageNum = pPageNum, bPageSize = pPageSize });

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
                    if (string.IsNullOrEmpty(((RollingTranModel)ParamIn).wBatchGuid)) {
                        IsShowPrinciple = true;
                        HeaderText = Lang.txtDetail;
                        Load_CounterRollingPrincipal(((RollingTranModel)ParamIn).wTranNo, _UcPagerVM.PageNum, _UcPagerVM.PageSize);
                    } else {
                        IsShowPrinciple = false;
                        HeaderText = Lang.txtRollingCentreDetail;
                        Load_CounterRollingPrincipalForRollingCentre(((RollingTranModel)ParamIn).wBatchGuid, ((RollingTranModel)ParamIn).wTranNo);
                    }
                    break;
            }
        }

        private async void Load_CounterRollingPrincipalForRollingCentre(string pBatchGuid, string pTranNo) {
            IsBusy = true;
            try {
                GetCounterRollingPrincipalDtlForRollingCentreRp _u = await _repository.GetCounterRollingPrincipalDtlForRollingCentre(new GetCounterRollingPrincipalDtlForRollingCentreRt() { pBatchGuid = pBatchGuid , pTranNo  = pTranNo });

                if (_u.wRecordCount > 0 && _u.msg == "OK") {
                    RollingCentreCapitalData = new ObservableCollection<GetCounterRollingPrincipalDtlForRollingCentreResult>(_u.wLst);
                    _UcPagerVM.RecordCount = RollingCentreCapitalData.Count();
                } else {
                    RollingCentreCapitalData = null;
                    _UcPagerVM.RecordCount = 0;
                }
            } finally {
                IsBusy = false;
            }
        }

        private void OnEditRollingCentre(Object pRecord) {
            if (pRecord == null || !(pRecord is GetCounterRollingPrincipalDtlForRollingCentreResult))
                return;

            if (string.IsNullOrEmpty((pRecord as GetCounterRollingPrincipalDtlForRollingCentreResult).wBatchGuid))
                return;

            Run_CloseCommand();

            CreatePage(typeof(RollingCenterDtlView).Module.Name, typeof(RollingCenterDtlView).FullName, ViewModelCode.ROLLCENTERDTL, new ModelBase() { bActionType = ActionType.EDIT, bAgentCodeIn = (pRecord as GetCounterRollingPrincipalDtlForRollingCentreResult).wAgentCodeIn, bGuid = (pRecord as GetCounterRollingPrincipalDtlForRollingCentreResult).wBatchGuid, bRefNo = (pRecord as GetCounterRollingPrincipalDtlForRollingCentreResult).wATARefNo }, ActionType.EDIT);
        }
        #endregion



    }

}