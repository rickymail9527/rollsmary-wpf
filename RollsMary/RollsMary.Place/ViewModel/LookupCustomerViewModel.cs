using GalaSoft.MvvmLight.Command;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Place.PlaceService;
using RollsMary.Place.Service;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.ObjectModel;
using System.Linq;

namespace RollsMary.Place.ViewModel {

    public class LookupCustomerViewModel : Base.ViewModel.ViewModelBase {

        public override void Cleanup() {
            if (__ucPagerVM != null) {
                __ucPagerVM.PropertyChanged -= __ucPagerVM_PropertyChanged;
                __ucPagerVM = null;
            }
            if (CustomerList != null) {
                CustomerList.Clear();
                CustomerList = null;
            }
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<LookupCustomerViewModel>(TypeKey);
        }

        #region private properties

        private IPlaceRepository __repository;
        private string __pAgentCodeIn;

        #endregion private properties

        #region public functions

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.LOOKUPCUSTOMER;
            ModuleTitle = Lang.typeLOOKUPCUSTOMER_Core;
            TitleName = Lang.typeLOOKUPCUSTOMER_Core;

            base.Set_ViewModel();
        }


        public override void Preload() {
            base.Preload();
            __pAgentCodeIn = ParamIn.bData as string;
            LoadData(__pAgentCodeIn, null, null, UcPagerVM.PageSize, UcPagerVM.PageNum);
        }

        public LookupCustomerViewModel(IPlaceRepository pRepository) {
            __repository = pRepository;
        }


        //public override void Run_ListViewExportCommand(object pListView) {
        //    base.Base_ListViewExport<GetCustomerByAgentCodeInResult>(pListView);
        //}

        #endregion public functions

        #region Data Binding

        private UcPagerViewModel __ucPagerVM;

        public UcPagerViewModel UcPagerVM {
            get {
                if (__ucPagerVM == null) {
                    __ucPagerVM = new UcPagerViewModel();
                    __ucPagerVM.PageSize = 10;
                    __ucPagerVM.PropertyChanged += __ucPagerVM_PropertyChanged;
                }
                return __ucPagerVM;
            }
        }

        private ObservableCollection<GetCustomerByAgentCodeInResult> __CustomerList;

        public ObservableCollection<GetCustomerByAgentCodeInResult> CustomerList {
            get { return __CustomerList; }
            set { Set(() => CustomerList, ref __CustomerList, value); }
        }

        #endregion Data Binding

        #region ICommands

        private RelayCommand<GetCustomerByAgentCodeInResult> __SelectCustomerCommand;

        public RelayCommand<GetCustomerByAgentCodeInResult> SelectCustomerCommand {
            get {
                if (__SelectCustomerCommand == null) {
                    __SelectCustomerCommand = new RelayCommand<GetCustomerByAgentCodeInResult>((pRecord) => SelectCustomer(pRecord));
                }
                return __SelectCustomerCommand;
            }
        }

        #endregion ICommands

        #region private functions

        private void SelectCustomer(GetCustomerByAgentCodeInResult pRecord) {
            ParamOut = new ModelBase() { bData = pRecord.wCustCName };
            PopupClose(true);
        }

        private void __ucPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                    LoadData(__pAgentCodeIn, null, null, UcPagerVM.PageSize, UcPagerVM.PageNum);
                    break;
            }
        }

        private async void LoadData(string pAgentCodeIn, string pRollTranNo, string pGroup, int pPageSize, int pPageNum) {
            IsBusy = true;
            try {
                GetCustomerByAgentCodeInRp _rp = await __repository.GetCustomerByAgentCodeIn(pAgentCodeIn, pRollTranNo, pGroup, pPageSize, pPageNum);
                if ((_rp.msg == "" || _rp.msg == "OK") && _rp.wRecordCount > 0) {
                    CustomerList = new ObservableCollection<GetCustomerByAgentCodeInResult>(_rp.wLst);
                    UcPagerVM.RecordCount = CustomerList.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                } else {
                    if (CustomerList != null) {
                        CustomerList.Clear();
                    }
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }
            } finally {
                IsBusy = false;
            }
        }

        #endregion private functions
    }
}