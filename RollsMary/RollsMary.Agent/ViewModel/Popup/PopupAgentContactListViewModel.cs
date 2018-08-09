using GalaSoft.MvvmLight.CommandWpf;
using RollsMary.Agent.AgentService;
using RollsMary.Agent.Model;
using RollsMary.Agent.Service;
using RollsMary.Agent.View;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Data;

namespace RollsMary.Agent.ViewModel.Popup {

    public class PopupAgentContactListViewModel : ViewModelBase {

        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PopupAgentContactListViewModel>(TypeKey);
        }

        private AgentRepository __repository = new AgentRepository();

        public PopupAgentContactListViewModel() {
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.POPUPAGENTCONTACTLIST;
            ModuleTitle = Lang.txtDetail;
            TitleName = Lang.txtDetail;

            base.Set_ViewModel();
        }

        public override void Preload() {
            if (ParamIn != null) {
                LoadContactLst();
            }

            base.Preload();
        }

        public override void Run_AddCommand() {
            ModelBase _param = new ModelBase() { bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.AGENTFOLLOWDTL, bAgentCodeIn = ParamIn.bAgentCodeIn };

            CreatePopup(typeof(AgentContactDtlView).Module.Name, typeof(AgentContactDtlView).FullName, "AgentContactDtlView", _param, true, _param.bActionType, false);

            base.Run_AddCommand();
        }


        private ObservableCollection<GetAgentContactByAgentCodeInResult> __contactLst;
        public ObservableCollection<GetAgentContactByAgentCodeInResult> ContactLst { get { return __contactLst; } set { Set(() => ContactLst, ref __contactLst, value); } }

        private string _Title;
        public string Title { get { return _Title; } set { Set(() => Title, ref _Title, value); } }

        private int __RecordCount = 0;
        public int RecordCount { get { return __RecordCount; } set { Set(() => RecordCount, ref __RecordCount, value); } }


        private async void LoadContactLst() {
            IsBusy = true;
            try {

                GetByAgentCodeIn _rt = new GetByAgentCodeIn() {
                    pAgentCodeIn = ParamIn.bAgentCodeIn
                };

                GetAgentContactByAgentCodeInRp _rp = await __repository.GetAgentContactByAgentCodeIn(_rt);
                if (_rp.msg == "OK" && _rp.wRecordCount > 0) {
                    ContactLst = new ObservableCollection<GetAgentContactByAgentCodeInResult>(_rp.wLst);
                    RecordCount = ContactLst.Count;
                }
            } finally {
                IsBusy = false;
            }

        }

        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            if (pRtnType == PopupResultType.Success && pFunctionCd == ViewModelCode.AGENTCONTACTDTL.ToString()) {
                LoadContactLst();
            }

            base.OnChild_Closed(pFunctionCd, pRtnType, pRtn);
        }
    }
}