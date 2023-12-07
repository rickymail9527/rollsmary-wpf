using GalaSoft.MvvmLight.Command;
using RollsMary.Base.BaseService;
using RollsMary.Base.Service;
using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows.Input;

namespace RollsMary.Base.ViewModel.Popup {
    public class PopupIVRStatusViewModel : ViewModelBase {
        private BaseRepository __repository = new BaseRepository();
        private CheckAgentIVRResultModel __CheckAgentIVRResultModel;
        public override void Cleanup() {
            base.Cleanup();
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PopupIVRStatusViewModel>(TypeKey);
        }

        public override void Preload() {
            LoadData();
            base.Preload();
        }

        #region Property Getter Setter

        private ObservableCollection<CheckAgentIVRResultDtlModel> __IVRTelData;
        public ObservableCollection<CheckAgentIVRResultDtlModel> IVRTelData { get { return __IVRTelData; } set { Set(() => IVRTelData, ref __IVRTelData, value); } }

        private string __AgentCName;
        public string AgentCName { get { return __AgentCName; } set { Set(() => AgentCName, ref __AgentCName, value); } }

        private string __AgentType;
        public string AgentType { get { return __AgentType; } set { Set(() => AgentType, ref __AgentType, value); } }

        public ICommand CancelCommand { get { return new RelayCommand(() => PopupClose(false)); } }
        #endregion Property Getter Setter

        #region Function
        private void LoadData() {
            __CheckAgentIVRResultModel = ParamIn.bData as CheckAgentIVRResultModel;
            IVRTelData = new ObservableCollection<CheckAgentIVRResultDtlModel>(__CheckAgentIVRResultModel.data);
            GetAgent_ByKeyRp_Base _a = __repository.GetAgent_ByKey(new BaseService.GetByAgentCodeIn_Base() { pAgentCodeIn = ParamIn.bAgentCodeIn });
            AgentCName = _a.wLst[0]?.wCName;
            AgentType = _a.wLst[0]?.wType;
            List<Tuple<string, string, string>> agentNameTypes = new List<Tuple<string, string, string>>();
            foreach (var item in IVRTelData.Select(a => a.agent_code_in).Distinct()) {
                _a = __repository.GetAgent_ByKey(new BaseService.GetByAgentCodeIn_Base() { pAgentCodeIn = item });
                if (_a.wLst.Count() > 0)
                    agentNameTypes.Add(new Tuple<string, string, string>(item, _a.wLst[0].wCName, _a.wLst[0].wType));
            }
            IVRTelData.Select(a => {
                a.wCName = agentNameTypes.Where(agt => agt.Item1 == a.agent_code_in).FirstOrDefault()?.Item2;
                //a.wType = agentNameTypes.Where(agt => agt.Item1 == a.agent_code_in).FirstOrDefault()?.Item3;
                return a;
            }).ToList();
        }
        #endregion Function

    }
}
