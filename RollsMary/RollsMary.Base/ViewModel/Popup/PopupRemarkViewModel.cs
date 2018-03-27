using GalaSoft.MvvmLight.Command;
using RollsMary.Base.BaseService;
using RollsMary.Base.Model.Messages;

using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System.Collections.ObjectModel;
using System.Windows.Input;

namespace RollsMary.Base.ViewModel.Popup {
    public class PopupRemarkViewModel : ViewModelBase {

        public override void Cleanup() {
            //if (AgentRemarkHisLst != null) {
            //    AgentRemarkHisLst.Clear();
            //}

            base.Cleanup();

            /*****一定要加***********************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PopupRemarkViewModel>(TypeKey);
            /************************************************/
        }

        public Service.BaseRepository __repository = new Service.BaseRepository();

        public PopupRemarkViewModel() {

        }

        private UcAgentLabelViewModel __UcAgentLabelVM;
        public UcAgentLabelViewModel UcAgentLabelVM {
            get {
                if (__UcAgentLabelVM == null) {
                    __UcAgentLabelVM = new UcAgentLabelViewModel();
                }
                return __UcAgentLabelVM;
            }
        }


        #region override

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.POPUPREMARK;
            ModuleTitle = DbLang.wGroupRemark;
            TitleName = DbLang.wGroupRemark;

            base.Set_ViewModel();
        }

        public override void Preload() {
            base.Preload();
            AgentRemarkPopupMessage _agentRemarkData = ParamIn.bData as AgentRemarkPopupMessage;
            if (_agentRemarkData != null) {
                AgentRemarkHisLst = new ObservableCollection<GetAgentRemarkHisForAgentSummayResult>(_agentRemarkData.AgentRemarkHisLst);
            }

            if (_agentRemarkData.AgentLabelList != null) {
                UcAgentLabelVM.AgentLabelList = new ObservableCollection<GetAgentLabelResult>(_agentRemarkData.AgentLabelList);
            } else if (!string.IsNullOrEmpty(ParamIn.bAgentCodeIn)) {
                UcAgentLabelVM.wAgentCodeIn = ParamIn.bAgentCodeIn;
            }
        }

        #endregion override

        #region function
        private ObservableCollection<GetAgentRemarkHisForAgentSummayResult> _AgentRemarkHisLst;
        public ObservableCollection<GetAgentRemarkHisForAgentSummayResult> AgentRemarkHisLst {
            get { return _AgentRemarkHisLst; }
            set { Set(() => AgentRemarkHisLst, ref _AgentRemarkHisLst, value); }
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
