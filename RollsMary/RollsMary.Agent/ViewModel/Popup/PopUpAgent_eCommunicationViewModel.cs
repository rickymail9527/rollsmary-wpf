using CRM.Data.Helpers;
using GalaSoft.MvvmLight.CommandWpf;
using RollsMary.Agent.AgentService;
using RollsMary.Agent.Model;
using RollsMary.Agent.Service;
using RollsMary.Agent.View;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Data;
using System.Xml.Linq;

namespace RollsMary.Agent.ViewModel.Popup
{

    public class PopUpAgent_eCommunicationViewModel : ViewModelBase
    {

        private GetAgentSummaryResult __AgentSummaryData = new GetAgentSummaryResult();
        public GetAgentSummaryResult AgentSummaryData
        {
            get
            {
                if (__AgentSummaryData == null)
                    __AgentSummaryData = new GetAgentSummaryResult();

                return __AgentSummaryData;
            }
            private set
            {
                Set(() => AgentSummaryData, ref __AgentSummaryData, value);
            }
        }

        private IAgentRepository __repository;

        public override void Cleanup()
        {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PopUpAgent_eCommunicationViewModel>(TypeKey);
        }



        public PopUpAgent_eCommunicationViewModel(IAgentRepository pRepository)
        {
            __repository = pRepository;
        }

        public override void Set_ViewModel()
        {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.AGENT_ECOMMUNICATION;
            ModuleTitle = Lang.txtDetail;
            TitleName = Lang.txtDetail;

            base.Set_ViewModel();
        }

        public override void Preload()
        {
            if (ParamIn != null)
            {
                if (ParamIn.bData is GetAgentSummaryResult)
                {
                    AgentSummaryData = (GetAgentSummaryResult)ParamIn.bData;
                }
                LoadData();
                LoadUsrSMSTel_ByUser(ParamIn.bAgentCodeIn);
            }
            base.Preload();
        }



        private GetAgent_ByKeyResult _agentDtlResult;
        public GetAgent_ByKeyResult AgentDtlResult
        {
            get
            {
                return _agentDtlResult;
            }
            set
            {
                Set(() => AgentDtlResult, ref _agentDtlResult, value);
            }
        }


        private DataList<GetUsrSMSTel_ByUserResult> __UsrSMSTel_ByUser;

        public DataList<GetUsrSMSTel_ByUserResult> UsrSMSTel_ByUser
        {
            get { return __UsrSMSTel_ByUser; }
            set
            {
                Set(() => UsrSMSTel_ByUser, ref __UsrSMSTel_ByUser, value);
            }
        }

        public override bool Before_SaveCommand()
        {

            return base.Before_SaveCommand();
        }


        public override void Run_SaveCommand()
        {
            Check_ActionCodeProcess("UPDATE", null);
            base.Run_SaveCommand();
        }


        private async void LoadData()
        {
            GetAgent_ByKeyRp _rp = await __repository.GetAgent_ByKey((AgentSummaryData == null) ? -1 : (AgentSummaryData.RowID));

            if (_rp != null)
            {
                if (_rp.msg == "OK" && _rp.wResult != null)
                {
                    AgentDtlResult = _rp.wResult;
                }
                else
                {
                    ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _rp.msg);
                }
            }
        }

        private async void LoadUsrSMSTel_ByUser(string pAgentCodeIn)
        {
            GetUsrSMSTel_ByUserRp _rp = await __repository.GetUsrSMSTel_ByUserAsync(new GetUsrSMSRt()
            {
                pAgentCodeIn = pAgentCodeIn
            });

            if (_rp.msg == "OK")
            {
                UsrSMSTel_ByUser = new DataList<GetUsrSMSTel_ByUserResult>(_rp.wLst.Where(w => w.wSMSGrp.StartsWith("SMS_")).ToList());
            }
        }


        public async void Save_Data()
        {
            List<GetUsrSMSTel_ByUserResult> _usrSMSTelChangeList = UsrSMSTel_ByUser.GetChange().ToList();

            var _rtn = await __repository.SetAgent(
                    new List<GetAgent_ByKeyResult>() { AgentDtlResult },
                    _usrSMSTelChangeList,
                    new List<GetUsrSMSGroupSetResult>(),
            new List<GetAgentAccountTypeTranV2LstResult>() { },
                    //new List<GetAgentAccountTypeTranV2LstResult>() { _AgentAccountTypeLog },
                    'U');

            if (_rtn.msg == "OK")
            {

                ShowMessage(DialogType.Information, Lang.global_msgSuccess);

                base.Run_CloseCommand(PopupResultType.Success);
            }
            else
            {

                ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rtn.msg);
            }

        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam)
        {

            switch (pActionType)
            {
                case "UPDATE":
                    Save_Data();
                    break;
            }
        }


        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn)
        {
            if (pRtnType == PopupResultType.Success && pFunctionCd == ViewModelCode.AGENTCONTACTDTL.ToString())
            {
                LoadData();
            }

            base.OnChild_Closed(pFunctionCd, pRtnType, pRtn);
        }
    }
}