using GalaSoft.MvvmLight.Command;
using RollsMary.Enquiry.Service;
using RollsMary.Enquiry.Model;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using RollsMary.Enquiry.EnquiryService;

namespace RollsMary.Enquiry.ViewModel.Popup {
    public class PopupTranLogDtlViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PopupTranLogDtlViewModel>(TypeKey);
        }

        private EnquiryRepository _repository = new EnquiryRepository();
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.AGENTLOGCHANGEDTL;
            ModuleTitle = Lang.action_DETAIL_type;
            this.TitleName = Lang.action_DETAIL_type;
            base.Set_ViewModel();
        }
        public override void Preload() {
            if (ParamIn.bData != null) {
                TranLogDetialList = new List<GetTranLogDetailResult>(ParamIn.bData as List<GetTranLogDetailResult>);
            }



            //Run_Base_Command(CommandLst.SearchCommand);
            base.Preload();
        }

        private List<GetTranLogDetailResult> _tranLogDetialList;
        public List<GetTranLogDetailResult> TranLogDetialList {
            get { return _tranLogDetialList; }
            set { Set(() => TranLogDetialList, ref _tranLogDetialList, value); }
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

        //public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
        //    if (pFunctionCd == ViewModelCode.AGENTLOGCHANGEDTL) {
        //        AgentDtlLogModel = new PopupAgentDtlLogModel();
        //        AgentDtlLogModel.pUpdBy = UpdateUserRid ?? 0;
        //        AgentDtlLogModel.pAuthBy = UpdateAuthRid ?? 0;
        //        ParamOut = new ModelBase() { bData = AgentDtlLogModel };
        //        base.Run_CloseCommand(PopupResultType.Success);
        //    }
        //}

        protected RelayCommand __SubmitCommand;
        public RelayCommand SubmitCommand {
            //get {
            //    return __SubmitCommand ??
            //           (__SubmitCommand =
            //               new RelayCommand(() => Submit())
            //           );
            //}
            get {
                return __SubmitCommand ??
                       (__SubmitCommand =
                           new RelayCommand(() => PopupClose(true))
                       );
            }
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

        //public void Submit() {
        //    Check_ActionCodeProcess("LOGCHANGE", new EditAgentMessage() { }, ViewModelCode.AGENTLOGCHANGEDTL);

        //}

        public void Cancel() {
            base.Run_CloseCommand();
        }
        #endregion


    }

}
