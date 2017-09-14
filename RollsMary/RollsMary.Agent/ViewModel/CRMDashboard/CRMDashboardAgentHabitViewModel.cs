using GalaSoft.MvvmLight.Command;
using RollsMary.Agent.AgentService;
using RollsMary.Base.Model;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.ObjectModel;

namespace RollsMary.Agent.ViewModel.CRMDashboard {
    public class CRMDashboardAgentHabitViewModel : RollsMary.Agent.ViewModel.UserControls.UcPopUpControlViewModel {

        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<CRMDashboardAgentHabitViewModel>(TypeKey);
        }

        #region private properties
        private AuthorizedModel __Authorized = null;

        private Service.IAgentRepository __repository;
        private ModelBase __checkActionCodeParam;

        public RelayCommand<object> ShowAgentHabitPanel_Command { get; private set; }
        #endregion

        //Constructor
        public CRMDashboardAgentHabitViewModel(Service.IAgentRepository pRepository) {
            __repository = pRepository;

            ShowAgentHabitPanel_Command = new RelayCommand<object>((param => CheckDetail(param as string)));
        }

        #region Command
        #endregion

        #region getters and setters
        //Pass from CRMDashboardViewModel
        private string __AgentCodeIn;
        public string AgentCodeIn { get { return __AgentCodeIn; } set { Set(() => AgentCodeIn, ref __AgentCodeIn, value); } }

        //Visablilty 
        private bool __IsShowAgentHabit = true;
        public bool IsShowAgentHabit { get { return __IsShowAgentHabit; } set { Set(() => IsShowAgentHabit, ref __IsShowAgentHabit, value); } }
        #endregion

        //Busy
        private bool __IsAgentHabitBusy;

        public bool IsAgentHabitBusy {
            get { return __IsAgentHabitBusy; }
            set { Set(() => IsAgentHabitBusy, ref __IsAgentHabitBusy, value); }
        }

        private ObservableCollection<GetAgentPerferenceResult> __AgentPerferenceList = new ObservableCollection<GetAgentPerferenceResult>();
        public ObservableCollection<GetAgentPerferenceResult> AgentPerferenceList { get { return __AgentPerferenceList; } set { Set(() => AgentPerferenceList, ref __AgentPerferenceList, value); } }

        private string __FilterAgentPerference = "";

        public string FilterAgentPerference {
            get { return __FilterAgentPerference; }
            set {
                Set(() => FilterAgentPerference, ref __FilterAgentPerference, value);
                Load_Agent_Habit();
            }
        }
        #region public function
        public async void Load_Agent_Habit() {
            try {
                IsAgentHabitBusy = true;

                AgentPerferenceList.Clear();

                GetAgentPerferenceRp _rp = await __repository.GetAgentPerference(new GetAgentPerferenceRt() {
                    pAgentCodeIn = this.AgentCodeIn,
                    pPerferenceType = __FilterAgentPerference
                });

                if (_rp.msg == "OK") {
                    if (_rp != null && _rp.wLst != null && _rp.wRecordCount > 0) {
                        AgentPerferenceList = new ObservableCollection<GetAgentPerferenceResult>(_rp.wLst);
                    } else {
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                }

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + ex.Message);
            } finally {
                IsAgentHabitBusy = false;
            }
        }

        #endregion

        #region private function

        private void CheckDetail(string DetailTitle) {

            switch (DetailTitle) {

                case "SHOWAGENTHABIT":
                    IsShowAgentHabit = true;
                    if (IsShowAgentHabit) {
                        Load_Agent_Habit();
                    }

                    break;

            }

            ResetShowDetail(DetailTitle);
        }

        private void ResetShowDetail(string DetailTitle) {
            IsShowAgentHabit = DetailTitle == "SHOWAGENTHABIT" ? IsShowAgentHabit : false;
        }

        #endregion
    }
}
