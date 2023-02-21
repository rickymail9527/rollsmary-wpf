using GalaSoft.MvvmLight.Command;
using RollsMary.Base.BaseService;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System.Collections.ObjectModel;
using System.Windows.Input;

namespace RollsMary.Base.ViewModel.Popup {
    public class PopCustomerRemarkViewModel : ViewModelBase {

        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PopCustomerRemarkViewModel>(TypeKey);
        }

        public Service.BaseRepository __repository = new Service.BaseRepository();

        public PopCustomerRemarkViewModel() {

        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.POPUPCUSTOMERREMARK;
            ModuleTitle = Lang.txtCustomerRemark;
            TitleName = Lang.txtCustomerRemark;

            base.Set_ViewModel();
        }
        public override void Preload() {
            base.Preload();
            GetCustomerRemarkResult[] arr = ParamIn.bData as GetCustomerRemarkResult[];
            if (arr != null) {
                CustomerRemarkLst = new ObservableCollection<GetCustomerRemarkResult>(arr);
            }


        }

        #region function
        private ObservableCollection<GetCustomerRemarkResult> _CustomerRemarkLst;
        public ObservableCollection<GetCustomerRemarkResult> CustomerRemarkLst {
            get { return _CustomerRemarkLst; }
            set { Set(() => CustomerRemarkLst, ref _CustomerRemarkLst, value); }
        }
        #endregion function

        #region ICommands

        private ICommand _CancelCommand;
        public ICommand CancelCommand {
            get {
                if (_CancelCommand == null) {
                    _CancelCommand = new RelayCommand(Run_CloseCommand);
                }
                return _CancelCommand;
            }
        }

        #endregion ICommands
    }
}
