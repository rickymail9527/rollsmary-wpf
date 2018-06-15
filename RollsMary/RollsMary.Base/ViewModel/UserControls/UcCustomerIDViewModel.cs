using GalaSoft.MvvmLight.Command;
using RollsMary.Base.BaseService;
using RollsMary.Base.Model;
using RollsMary.Share.Global.Constants;
using System.Linq;
using System.Windows.Input;

namespace RollsMary.Base.ViewModel.UserControls {
    public class UcCustomerIDViewModel : ViewModelBase, IShortItem {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcCustomerIDViewModel>(TypeKey);
        }

        public Service.BaseRepository __repository = new Service.BaseRepository();
        public GetCustomerByTelbCustIdOrRIdRt _rt;
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.UCCUSTOMERID;
            ModuleTitle = "Uc CustoemrID";
        }

        private GetCustomerByTelbCustIdOrRIdResult _SelectedCustomerResult;
        public GetCustomerByTelbCustIdOrRIdResult SelectedCustomerResult {
            get { return _SelectedCustomerResult; }
            set {
                Set(() => SelectedCustomerResult, ref _SelectedCustomerResult, value);
            }
        }

        private string _wCustomerText = RollsMary.Share.Resources.Lang.global_txtCustomerAcc;
        public string wCustomerText {
            get { return _wCustomerText; }
            set { Set(() => wCustomerText, ref _wCustomerText, value); }
        }

        private string _wCustomerCode;
        public string wCustomerCode {
            get { return _wCustomerCode; }
            set {
                Set(() => wCustomerCode, ref _wCustomerCode, value);
            }
        }

        private string _wCustomerCName;
        public string wCustomerCName {
            get { return _wCustomerCName; }
            set {
                Set(() => wCustomerCName, ref _wCustomerCName, value);
            }
        }

        private string _wTelbCurrCode;
        public string wTelbCurrCode {
            get { return _wTelbCurrCode; }
            set {
                Set(() => wTelbCurrCode, ref _wTelbCurrCode, value);
            }
        }

        private string _wAgentCodeIn;
        public string wAgentCodeIn {
            get { return _wAgentCodeIn; }
            set {
                Set(() => wAgentCodeIn, ref _wAgentCodeIn, value);
            }
        }

        private bool _IsReadOnlyCustomer;
        public bool IsReadOnlyCustomer {
            get { return _IsReadOnlyCustomer; }
            set {
                Set(() => IsReadOnlyCustomer, ref _IsReadOnlyCustomer, value);
            }
        }

        private long _wCustomerID;
        public long wCustomerID {
            get { return _wCustomerID; }
            set {
                if (value != _wCustomerID) {
                    _wCustomerID = value;
                    if (!string.IsNullOrEmpty(value.ToString())) {
                        _rt = new GetCustomerByTelbCustIdOrRIdRt();
                        _rt.pRowID = _wCustomerID;
                        _rt.pCustID = string.Empty;
                        LoadCustomer(_rt);
                    }
                }
            }
        }

        private ICommand __CustomerCode_LostFocusCommand;
        public ICommand CustomerCode_LostFocusCommand {
            get {
                if (__CustomerCode_LostFocusCommand == null) {
                    __CustomerCode_LostFocusCommand = new RelayCommand<object>((param) => OnCustomerCode_LostFocusData((param as string)));
                }
                return __CustomerCode_LostFocusCommand;
            }
        }

        private void OnCustomerCode_LostFocusData(string pInputCustCode) {
            pInputCustCode = pInputCustCode ?? wCustomerCode;
            if (!string.IsNullOrEmpty(pInputCustCode)) {
                wCustomerCode = pInputCustCode.ToUpper();
                _rt = new GetCustomerByTelbCustIdOrRIdRt();
                _rt.pRowID = 0;
                _rt.pCustID = wCustomerCode;
                LoadCustomer(_rt);
            } else {
                Reset();
            }
        }

        public void Reset() {
            wAgentCodeIn = "";
            wCustomerCode = "";
            wCustomerCName = "";
            wCustomerID = 0;
            SelectedCustomerResult = null;
        }

        private async void LoadCustomer(GetCustomerByTelbCustIdOrRIdRt rt) {
            GetCustomerByTelbCustIdOrRIdRp rp = await __repository.GetCustomerByTelbCustIdOrRId(rt);
            SelectedCustomerResult = rp.wLst.FirstOrDefault();
            if (SelectedCustomerResult != null) {
                wAgentCodeIn = SelectedCustomerResult.wAgentCodeIn;
                wCustomerID = SelectedCustomerResult.RowID;
                wCustomerCode = SelectedCustomerResult.wTelbCustomerID;
                wTelbCurrCode = SelectedCustomerResult.wTelbCurrCode;
                wCustomerCName = SelectedCustomerResult.wCustCName;
            } else {
                Reset();
            }
        }

        public string ToString() {
            string _str = string.Empty;
            return _str;
        }

        public ShortSearchPanelItemModel ToShortItem() {
            string _desc = string.Empty;
            if (!string.IsNullOrEmpty(wCustomerCode)) {
                _desc = string.Format("{0} {1}", wCustomerCode, wCustomerCName);
            }
            return new ShortSearchPanelItemModel() { ItemTitle = wCustomerText, ItemValue = _desc };
        }
    }
}
