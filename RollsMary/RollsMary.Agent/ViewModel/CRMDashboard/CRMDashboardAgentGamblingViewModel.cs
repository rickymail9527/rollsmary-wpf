using GalaSoft.MvvmLight.Command;
using RollsMary.Agent.AgentService;
using RollsMary.Base.Model;
using RollsMary.Share.Models;
using System;
using System.Collections.ObjectModel;

namespace RollsMary.Agent.ViewModel.CRMDashboard {
    public class CRMDashboardAgentGamblingViewModel : RollsMary.Agent.ViewModel.UserControls.UcPopUpControlViewModel {

        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<CRMDashboardAgentGamblingViewModel>(TypeKey);
        }

        #region private properties
        private AuthorizedModel __Authorized = null;

        private Service.IAgentRepository __repository;
        private ModelBase __checkActionCodeParam;

        public RelayCommand<object> ShowAgentGamblingPanel_Command { get; private set; }
        #endregion

        //Constructor
        public CRMDashboardAgentGamblingViewModel(Service.IAgentRepository pRepository) {
            __repository = pRepository;


            ShowAgentGamblingPanel_Command = new RelayCommand<object>((param) => Check_Detail(param as string));
            //PopPageCommand = new RelayCommand<object>((param) => Pop_Page(param));

        }

        #region Command

        #endregion

        #region getters and setters
        //Pass from CRMDashboardViewModel
        private string __AgentCodeIn;
        public string AgentCodeIn { get { return __AgentCodeIn; } set { Set(() => AgentCodeIn, ref __AgentCodeIn, value); } }

        //Visablilty 
        private bool __IsShowAgentGambling = true;
        public bool IsShowAgentGambling { get { return __IsShowAgentGambling; } set { Set(() => IsShowAgentGambling, ref __IsShowAgentGambling, value); } }

        //Busy
        private bool __IsAgentGamblingBusy;

        private string _PanelHeight = "250";
        public string PanelHeight { get { return _PanelHeight; } set { Set(() => PanelHeight, ref _PanelHeight, value); } }

        public bool IsAgentGamblingBusy {
            get { return __IsAgentGamblingBusy; }
            set { Set(() => IsAgentGamblingBusy, ref __IsAgentGamblingBusy, value); }
        }

        private ObservableCollection<GetAgentWinLossByYearsResult> __agentWinLossByYearsLst;
        public ObservableCollection<GetAgentWinLossByYearsResult> AgentWinLossByYearsLst {
            get { return __agentWinLossByYearsLst; }
            private set {
                Set(() => AgentWinLossByYearsLst, ref __agentWinLossByYearsLst, value);
            }
        }


        private string __FilterAgentGamingProductsLocation = "macau";

        public string FilterAgentGamingProductsLocation {
            get { return __FilterAgentGamingProductsLocation; }
            set {
                Set(() => FilterAgentGamingProductsLocation, ref __FilterAgentGamingProductsLocation, value);
                Load_Agent_Gambling();
            }
        }
        #endregion



        #region public function
        public async void Load_Agent_Gambling() {
            try {
                IsAgentGamblingBusy = true;

                GetAgentWinLossByYearsRp _rp = await __repository.GetAgentWinLossByYears(new GetAgentWinLossByYearsRt() {
                    pAgentCodeIn = this.AgentCodeIn,
                    pLocation = FilterAgentGamingProductsLocation,
                    pShowRollingType = ""
                });

                AgentWinLossByYearsLst = new ObservableCollection<GetAgentWinLossByYearsResult>(_rp.wLst);

            } catch (Exception ex) {
                throw ex;
            } finally {
                IsAgentGamblingBusy = false;
            }
        }


        #endregion

        #region private function
        private void Check_Detail(string DetailTitle) {


            switch (DetailTitle) {

                case "SHOWAGENTGAMBLING":
                    IsShowAgentGambling = true;
                    if (IsShowAgentGambling) {
                        Load_Agent_Gambling();
                    }

                    break;

            }

            ResetShowDetail(DetailTitle);
        }

        private void ResetShowDetail(string DetailTitle) {
            IsShowAgentGambling = DetailTitle == "SHOWAGENTGAMBLING" ? IsShowAgentGambling : false;
        }


        #endregion
    }
}
