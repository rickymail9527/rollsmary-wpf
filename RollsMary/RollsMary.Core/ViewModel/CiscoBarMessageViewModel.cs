using GalaSoft.MvvmLight.Command;
using GalaSoft.MvvmLight.Messaging;
using RollsMary.Base.ViewModel;
using RollsMary.Core.CoreService;
using RollsMary.Core.Service;
using RollsMary.Core.ViewModel.UserControls;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.ObjectModel;
using System.Threading.Tasks;
using System.Windows.Input;

namespace RollsMary.Core.ViewModel {

    public class CiscoBarMessageViewModel : ViewModelBase {

        public override void Cleanup() {
            Messenger.Default.Unregister(this);
            CiscoBarVM = null;
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<CiscoBarMessageViewModel>(TypeKey);
        }

        #region private properties

        private ObservableCollection<GetAgentByTelNoResult> __telExtDataList = new ObservableCollection<GetAgentByTelNoResult>();

        #endregion private properties

        //Constructor
        public CiscoBarMessageViewModel(ICoreRepository pRepository) {
            ShowTelExtAgentCommand = new RelayCommand<object>(OnShowTelExtAgentCommand);
        }

        #region commands

        public ICommand ShowTelExtAgentCommand { get; private set; }

        #endregion commands

        #region getters and setters

        private CiscoBarViewModel __ciscoBarVM = null;

        public CiscoBarViewModel CiscoBarVM {
            get {
                if (__ciscoBarVM == null)
                    __ciscoBarVM = new CiscoBarViewModel();

                return __ciscoBarVM;
            }

            private set {
                Set(() => CiscoBarVM, ref __ciscoBarVM, value);
            }
        }

        public ICommand CloseCommand { get { return new RelayCommand(() => this.OnCloseCommand()); } }

        #endregion getters and setters

        #region public functions

        public override void Preload() {
            base.Preload();
            if (ParamIn is ModelBase && ParamIn.bData is CiscoBarViewModel) {
                CiscoBarViewModel _vm = ParamIn.bData as CiscoBarViewModel;
                CiscoBarVM = _vm;
                CiscoBarVM.PropertyChanged += CiscoBarVM_PropertyChanged;
            }

            DelayClose();
        }

        private async void DelayClose() {
            await Task.Run(() => System.Threading.Thread.Sleep(30 * 1000));

            if (!CiscoBarVM.IsReplying)
                OnCloseCommand();
        }

        private void CiscoBarVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (e.PropertyName == "TelExtDisplayStr") {
                if (CiscoBarVM.TelExtDisplayStr == "") {
                    Cleanup();
                    base.Run_CloseCommand();
                }
            }
        }


        public override void Set_ViewModel() {
            this.FunctionCd = ViewModelCode.TEL_EXT;
            TitleName = Lang.txtTelExtAgent;
            base.Set_ViewModel();
        }

        #endregion public functions

        #region private functions

        private void OnShowTelExtAgentCommand(object pData) {
            Run_CloseCommand();
            if (pData is GetAgentByTelNoResult)
                CreatePopup_AgentSummary((pData as GetAgentByTelNoResult).wAgentCodeIn);
        }

        private void OnCloseCommand() {
            Cleanup();
            PopupClose(false);
        }

        #endregion private functions
    }
}