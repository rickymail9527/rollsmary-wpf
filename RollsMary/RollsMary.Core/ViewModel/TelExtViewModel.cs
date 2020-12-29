using GalaSoft.MvvmLight.Command;
using GalaSoft.MvvmLight.Messaging;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Core.CoreService;
using RollsMary.Core.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows.Input;

namespace RollsMary.Core.ViewModel {

    public class TelExtViewModel : ViewModelBase {

        public override void Cleanup() {
            Messenger.Default.Unregister(this);
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<TelExtViewModel>(TypeKey);
        }

        #region private properties

        private ObservableCollection<GetAgentByTelNoResult> __telExtDataList = new ObservableCollection<GetAgentByTelNoResult>();

        #endregion private properties

        //Constructor
        public TelExtViewModel(ICoreRepository pRepository) {
            ShowTelExtAgentCommand = new RelayCommand<object>(OnShowTelExtAgentCommand);
        }

        #region commands

        public ICommand ShowTelExtAgentCommand { get; private set; }

        #endregion commands

        #region getters and setters

        public ObservableCollection<GetAgentByTelNoResult> TelExtDataList {
            get { return __telExtDataList; }
            set {
                Set(() => TelExtDataList, ref __telExtDataList, value);
            }
        }

        #endregion getters and setters

        #region public functions

        public override void Preload() {
            base.Preload();
            if (ParamIn is ModelBase && ParamIn.bData is List<GetAgentByTelNoResult>)
                TelExtDataList = new ObservableCollection<GetAgentByTelNoResult>(ParamIn.bData as List<GetAgentByTelNoResult>);
        }


        public override void Set_ViewModel() {
            this.FunctionCd = ViewModelCode.TEL_EXT;
            base.Set_ViewModel();
        }

        #endregion public functions

        #region private functions

        private void OnShowTelExtAgentCommand(object pData) {
            Run_CloseCommand();
            if (pData is GetAgentByTelNoResult) {
                if ((pData as GetAgentByTelNoResult).wCiscoType == ENUM_CISCO_TYPE.CALL_IN) {
                    if (SysInfo.CiscoIn != null) {
                        SysInfo.CiscoIn.AgentCodeIn = (pData as GetAgentByTelNoResult).wAgentCodeIn;
                        SysInfo.CiscoIn.AgentCode = (pData as GetAgentByTelNoResult).wAgentCode;
                        SysInfo.CiscoIn.AgentName = (pData as GetAgentByTelNoResult).wCName;
                        SysInfo.CiscoIn.TelAgentList = TelExtDataList.ToList().Select(s => new TelAgentModel() { AgentCodeIn = s.wAgentCodeIn, CountryCode = SysInfo.CiscoIn.CountryCode, TelNo = SysInfo.CiscoIn.TelNo }).ToList();

                        Messenger.Default.Send(new CiscoDataMessage { IsHandled = true });
                    }
                } else if ((pData as GetAgentByTelNoResult).wCiscoType == ENUM_CISCO_TYPE.CALL_OUT) {
                    if (SysInfo.CiscoOut != null) {
                        SysInfo.CiscoOut.AgentCodeIn = (pData as GetAgentByTelNoResult).wAgentCodeIn;
                        SysInfo.CiscoOut.AgentCode = (pData as GetAgentByTelNoResult).wAgentCode;
                        SysInfo.CiscoOut.AgentName = (pData as GetAgentByTelNoResult).wCName;
                        SysInfo.CiscoOut.TelAgentList = TelExtDataList.ToList().Select(s => new TelAgentModel() { AgentCodeIn = s.wAgentCodeIn, CountryCode = SysInfo.CiscoOut.CountryCode, TelNo = SysInfo.CiscoOut.TelNo }).ToList();

                        Messenger.Default.Send(new CiscoDataMessage { IsHandled = true });
                    }
                }

                CreatePopup_AgentSummary((pData as GetAgentByTelNoResult).wType != "AGENT" ? (pData as GetAgentByTelNoResult).wUpLvlAgentCodeIn : (pData as GetAgentByTelNoResult).wAgentCodeIn);
            }
        }

        #endregion private functions
    }
}