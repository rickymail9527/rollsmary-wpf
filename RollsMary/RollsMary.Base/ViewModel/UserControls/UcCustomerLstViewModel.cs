using GalaSoft.MvvmLight.Command;
using RollsMary.Base.BaseService;
using RollsMary.Base.Model;
using System.Collections.Generic;
using System.Linq;
using System.Windows.Input;

namespace RollsMary.Base.ViewModel.UserControls {

    public class UcCustomerLstViewModel : ViewModelBase, IShortItem {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcCustomerLstViewModel>(TypeKey);
        }

        public Service.BaseRepository __repository = new Service.BaseRepository();

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = "UCCUSTOMERLST";
        }

        public string CustomerResult {
            get {
                return string.Empty;
            }
        }

        private string _wCustCName = "";
        private string _wGroup = "";
        private string _wRollTranNo = "";
        private string _wAgentCodeIn = "";
        private string _wCustSearchName = "";

        public string wAgentCodeIn {
            get { return _wAgentCodeIn; }
            set {
                Set(() => wAgentCodeIn, ref _wAgentCodeIn, value);
                GetCustomerLst();
                RaisePropertyChanged("CustomerDataLst");
            }
        }

        public string wGroup {
            get { return _wGroup; }
            set {
                Set(() => wGroup, ref _wGroup, value);
            }
        }

        public string wRollTranNo {
            get { return _wRollTranNo; }
            set {
                Set(() => wRollTranNo, ref _wRollTranNo, value);
            }
        }

        public string wCustCName {
            get { return _wCustCName; }
            set {
                Set(() => wCustCName, ref _wCustCName, value);
            }
        }

        public string wCustSearchName {
            get { return _wCustSearchName; }
            set {
                Set(() => wCustSearchName, ref _wCustSearchName, value);
            }
        }

        private ICommand _getCustomerCommand;
        private ICommand _searchCustomerCommand;

        public ICommand GetCustomerCommand {
            get {
                if (_getCustomerCommand == null) {
                    _getCustomerCommand = new RelayCommand(OnGetCustomerCommand);
                }
                return _getCustomerCommand;
            }
        }

        public ICommand SearchCustomerCommand {
            get {
                if (_searchCustomerCommand == null) {
                    _searchCustomerCommand = new RelayCommand(OnSearchCustomerCommand);
                }
                return _searchCustomerCommand;
            }
        }

        private void OnGetCustomerCommand() {
            __repository = new Service.BaseRepository();
            GetCustomerLst();
        }

        private void OnSearchCustomerCommand() {
            CustomerDataLst = CustomerDataLst.Where(q => q.wCustCName.ToUpper().Contains(wCustSearchName.ToUpper())).ToList();
            RaisePropertyChanged("CustomerDataLst");
        }

        private async void GetCustomerLst() {
            GetCustomerUCRt _rt = new GetCustomerUCRt() {
                pAgentCodeIn = _wAgentCodeIn,
                pGroup = _wGroup,
                pRollTranNo = _wRollTranNo
            };
            GetCustomerUCRp _rtn = await __repository.GetCustomerUCAsync(_rt);
            if (_rtn.wCustomerLst != null) {
                CustomerDataLst = _rtn.wCustomerLst.ToList();
            }
        }

        private List<GetCustomer_UserControlResult> _CustomerDataLst;

        public List<GetCustomer_UserControlResult> CustomerDataLst {
            get { return _CustomerDataLst; }
            set {
                Set(() => CustomerDataLst, ref _CustomerDataLst, value);
            }
        }


        private GetCustomer_UserControlResult _CustomerData;

        public GetCustomer_UserControlResult CustomerData {
            get { return _CustomerData; }
            set {
                Set(() => CustomerData, ref _CustomerData, value);
            }
        }

        public string ToString() {
            string _str = string.Empty;
            return _str;
        }

        public ShortSearchPanelItemModel ToShortItem() {
            return new ShortSearchPanelItemModel() { ItemTitle = "", ItemValue = wCustCName };
        }

        //private Visibility _isVisbrdMissingIVRPwd = Visibility.Collapsed;

        //public Visibility isVisbrdMissingIVRPwd {
        //    get { return _isVisbrdMissingIVRPwd; }
        //    set { Set(() => isVisbrdMissingIVRPwd, ref _isVisbrdMissingIVRPwd, value); }
        //}
    }
}