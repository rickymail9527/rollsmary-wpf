using GalaSoft.MvvmLight.Command;
using RollsMary.Base.BaseService;
using RollsMary.Base.Service;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Linq;
using System.Windows.Input;

namespace RollsMary.Base.ViewModel.Popup {
    public class PopupAgentRelateViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PopupAgentRelateViewModel>(TypeKey);
        }

        private IBaseRepository __repository;
        private static readonly string[] RELATED_RELATION_KEYS = new string[] { "AGENT", "NORELATION" };

        public PopupAgentRelateViewModel(IBaseRepository pRepository) { __repository = pRepository; }

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.AGENTRELATION;
            ModuleTitle = Lang.txtRelateAgent;
            TitleName = Lang.txtRelateAgent;

            base.Set_ViewModel();
        }

        public override void Preload() {

            if (ParamIn != null) {
                Load_Data((GetAgentRelationRt)ParamIn.bRt);

                if (((GetAgentRelationRt)ParamIn.bRt).pOtherAgent == 'N') {
                    RelateSource = Func.Get_ValueSource("AGENT_RELATE", false).Where(q => RELATED_RELATION_KEYS.Contains(q.Key)).ToList();
                } else {
                    RelateSource = Func.Get_ValueSource("AGENT_RELATE", false).Where(q => !RELATED_RELATION_KEYS.Contains(q.Key)).ToList();
                }
            }
            base.Preload();
        }

        #region UC

        private UcAgentViewModel __UcAgentVM;
        public UcAgentViewModel UcAgentVM {
            get {
                if (__UcAgentVM == null) {
                    __UcAgentVM = new UcAgentViewModel() { isVisCName = System.Windows.Visibility.Collapsed, IncludeTerminate = "I" };
                    __UcAgentVM.PropertyChanged += UcAgentVM_PropertyChanged;
                }
                return __UcAgentVM;
            }
        }

        #endregion

        #region Command
        protected RelayCommand __SubmitCommand;
        public RelayCommand SubmitCommand {
            get {
                return __SubmitCommand ??
                       (__SubmitCommand =
                           new RelayCommand(Submit_Data)
                       );
            }
        }

        protected RelayCommand __CancelCommand;
        public RelayCommand CancelCommand {
            get {
                return __CancelCommand ??
                       (__CancelCommand =
                           new RelayCommand(() => PopupClose(false))
                       );
            }
        }

        private ICommand __DelCommand;
        public ICommand DelCommand {
            get {
                if (__DelCommand == null) {
                    __DelCommand = new RelayCommand<object>((param) => Del_Data((GetAgentRelationResult)param));
                }
                return __DelCommand;
            }
        }
        #endregion

        #region Data Binding

        private DataList<GetAgentRelationResult> __AgentRelationData = new DataList<GetAgentRelationResult>();
        public DataList<GetAgentRelationResult> AgentRelationData { get { return __AgentRelationData; } set { Set(() => AgentRelationData, ref __AgentRelationData, value); } }

        private List<Share.Models.Option> __RelateSource = new List<Share.Models.Option>();

        public List<Share.Models.Option> RelateSource { get { return __RelateSource; } set { Set(() => RelateSource, ref __RelateSource, value); } }

        #endregion

        #region Event

        private void UcAgentVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {

            if (e.PropertyName == "wAgentCodeIn") {
                if (sender != null) {
                    if (UcAgentVM.wAgentCodeIn != null) {
                        if (!AgentRelationData.Where(q => q.wRelateAgentCodeIn == UcAgentVM.wAgentCodeIn).Any() &&
                            UcAgentVM.wAgentCodeIn != ParamIn.bAgentCodeIn) {

                            AgentRelationData.Add(new GetAgentRelationResult() {
                                RowID = 0,
                                wAgentCodeIn = ParamIn.bAgentCodeIn,
                                wRelateAgentCodeIn = UcAgentVM.wAgentCodeIn,
                                wAgentCode = UcAgentVM.wAgentCode,
                                wAgentCode_Display = UcAgentVM.wAgentCode_DisPlay,
                                wCName = UcAgentVM.wAgentCName,
                                wCompNo = LoginInfo.wCompNo,
                                wCageCodeIn = LoginInfo.wCageCodeIn,
                                wStatus = 'A',
                                wRelation = RelateSource.Select(q => q.Key).FirstOrDefault() ?? ""
                            });
                        }
                        UcAgentVM.Reset();
                    }

                }
            }
        }

        #endregion

        #region Function

        private void Submit_Data() {
            if (AgentRelationData.GetChange().Count > 0) {
                Check_ActionCodeProcess("UPDATE", null);
            }
        }
        private void Set_Data() {

            List<GetAgentRelationResult> _UpdateData = new List<GetAgentRelationResult>(AgentRelationData.GetChange());
            foreach (var item in _UpdateData) {
                item.wUpdBy = UpdateUserRid ?? 0;
            }

            SetAgentRelationRp _rtn = __repository.SetAgentRelation(new SetAgentRelationRt() { bMainCompNo = LoginInfo.wCompMainNo, pLst = _UpdateData.ToArray() });

            if (_rtn.ErrCode == 0) {
                ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                Run_CloseCommand(PopupResultType.Success);
            } else {
                ShowMessage(DialogType.Error, string.Format("{0}({1})", Lang.global_msgFail, _rtn.ErrCode) + "\n" + _rtn.msg);
            }

        }
        private async void Load_Data(GetAgentRelationRt pRt) {

            GetAgentRelationRp _u = await __repository.GetAgentRelationAsync(pRt);

            if (_u.wRecordCount > 0) {
                AgentRelationData = new DataList<GetAgentRelationResult>(_u.wLst);
            } else {
                AgentRelationData = new DataList<GetAgentRelationResult>();
            }

        }
        private void Del_Data(GetAgentRelationResult pItem) {
            AgentRelationData.Remove(pItem);
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {

            switch (pActionType) {
                case "UPDATE":
                    Set_Data();
                    break;
            }
        }

        #endregion




    }

}