using GalaSoft.MvvmLight.Command;
using RollsMary.Agent.Model;
using RollsMary.Agent.Service;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;

namespace RollsMary.Agent.ViewModel.Popup {
    public class PopupAgentDtlLogChangeViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PopupAgentDtlLogChangeViewModel>(TypeKey);
        }

        private AgentRepository _repository = new AgentRepository();
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.AGENTLOGCHANGEDTL;
            ModuleTitle = Lang.action_DETAIL_type;
            this.TitleName = Lang.action_DETAIL_type;
            base.Set_ViewModel();
        }
        public override void Preload() {
            if (ParamIn.bData != null) {
                AgentChangedFieldList = new List<AgentUpdateInfoViewModel>(ParamIn.bData as List<AgentUpdateInfoViewModel>);
            }



            //Run_Base_Command(CommandLst.SearchCommand);
            base.Preload();
        }

        private List<AgentUpdateInfoViewModel> _agentChangedFieldList;
        public List<AgentUpdateInfoViewModel> AgentChangedFieldList {
            get { return _agentChangedFieldList; }
            set { Set(() => AgentChangedFieldList, ref _agentChangedFieldList, value); }
        }

        private PopupAgentDtlLogModel __agentDtlLogModel;
        public PopupAgentDtlLogModel AgentDtlLogModel {
            get { return __agentDtlLogModel; }
            set {
                if (__agentDtlLogModel != value) {
                    __agentDtlLogModel = value;
                }
            }
        }

        #region Function
        private async void LoadData() {
            try {
                IsBusy = true;
            } catch (Exception ex) {
                throw ex;
            } finally {
                IsBusy = false;
            }
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            if (pFunctionCd == ViewModelCode.AGENTLOGCHANGEDTL) {
                AgentDtlLogModel = new PopupAgentDtlLogModel();
                AgentDtlLogModel.pUpdBy = UpdateUserRid ?? 0;
                AgentDtlLogModel.pAuthBy = UpdateAuthRid ?? 0;
                ParamOut = new ModelBase() { bData = AgentDtlLogModel };
                base.Run_CloseCommand(PopupResultType.Success);
            }
        }

        protected RelayCommand __SubmitCommand;
        public RelayCommand SubmitCommand {
            get {
                return __SubmitCommand ??
                       (__SubmitCommand =
                           new RelayCommand(() => Submit())
                       );
            }
            //get {
            //    return __SubmitCommand ??
            //           (__SubmitCommand =
            //               new RelayCommand(() => PopupClose(true))
            //           );
            //}
        }

        protected RelayCommand __CancelCommand;
        public RelayCommand CancelCommand {
            get {
                return __CancelCommand ??
                       (__CancelCommand =
                           new RelayCommand(() => Cancel())
                       );
            }
        }

        public void Submit() {
            Check_ActionCodeProcess("LOGCHANGE", new EditAgentMessage() { }, ViewModelCode.AGENTLOGCHANGEDTL);

        }

        public void Cancel() {
            base.Run_CloseCommand();
        }
        #endregion


    }

}
