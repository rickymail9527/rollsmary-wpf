using GalaSoft.MvvmLight.Command;
using RollsMary.Agent.AgentService;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows.Input;

namespace RollsMary.Agent.ViewModel.CRMDashboard {
    public class CRMDashboardAgentHabitViewModel : RollsMary.Agent.ViewModel.UserControls.UcPopUpControlViewModel {

        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<CRMDashboardAgentHabitViewModel>(TypeKey);
        }

        #region private properties

        private Service.IAgentRepository __repository;

        public RelayCommand<object> ShowAgentHabitPanel_Command { get; private set; }
        #endregion

        //Constructor
        public CRMDashboardAgentHabitViewModel(Service.IAgentRepository pRepository) {
            __repository = pRepository;

            //ShowAgentHabitPanel_Command = new RelayCommand<object>((param => CheckDetail(param as string)));
        }

        #region Command

        private ICommand _editPrefrenceCommand;
        public ICommand EditPrefrenceCommand {
            get {
                if (_editPrefrenceCommand == null) {
                    _editPrefrenceCommand = new RelayCommand(() => EditPrefrenceData());
                }
                return _editPrefrenceCommand;
            }
        }

        #endregion

        #region getters and setters
        //Pass from CRMDashboardViewModel
        private string __AgentCodeIn;
        public string AgentCodeIn { get { return __AgentCodeIn; } set { Set(() => AgentCodeIn, ref __AgentCodeIn, value); } }

        private string __ownerCodeIn;
        public string OwnerCodeIn { get { return __ownerCodeIn; } set { Set(() => OwnerCodeIn, ref __ownerCodeIn, value); } }

        #endregion

        //Busy
        private bool __IsAgentHabitBusy;

        public bool IsAgentHabitBusy {
            get { return __IsAgentHabitBusy; }
            set { Set(() => IsAgentHabitBusy, ref __IsAgentHabitBusy, value); }
        }


        private ObservableCollection<GetAgentPerferenceResult> __AgentPerferenceList = new ObservableCollection<GetAgentPerferenceResult>();
        public ObservableCollection<GetAgentPerferenceResult> AgentPerferenceList { get { return __AgentPerferenceList; } set { Set(() => AgentPerferenceList, ref __AgentPerferenceList, value); } }


        private List<GetAgentPreferenceByAgentResult> _EatList = new List<GetAgentPreferenceByAgentResult>();
        public List<GetAgentPreferenceByAgentResult> EatList { get { return _EatList; } set { Set(() => EatList, ref _EatList, value); } }

        private List<GetAgentPreferenceByAgentResult> _StayList = new List<GetAgentPreferenceByAgentResult>();
        public List<GetAgentPreferenceByAgentResult> StayList { get { return _StayList; } set { Set(() => StayList, ref _StayList, value); } }

        private List<GetAgentPreferenceByAgentResult> _TravelList = new List<GetAgentPreferenceByAgentResult>();
        public List<GetAgentPreferenceByAgentResult> TravelList { get { return _TravelList; } set { Set(() => TravelList, ref _TravelList, value); } }

        private List<GetAgentPreferenceByAgentResult> _ShoppingList = new List<GetAgentPreferenceByAgentResult>();
        public List<GetAgentPreferenceByAgentResult> ShoppingList { get { return _ShoppingList; } set { Set(() => ShoppingList, ref _ShoppingList, value); } }

        private List<GetAgentPreferenceByAgentResult> _EntertainmentList = new List<GetAgentPreferenceByAgentResult>();
        public List<GetAgentPreferenceByAgentResult> EntertainmentList { get { return _EntertainmentList; } set { Set(() => EntertainmentList, ref _EntertainmentList, value); } }

        private string __wEntertainmentUpdBy;
        public string wEntertainmentUpdBy {
            get { return __wEntertainmentUpdBy; }
            set { Set(() => wEntertainmentUpdBy, ref __wEntertainmentUpdBy, value); }
        }

        private string __wEntertainmentUpdt;
        public string wEntertainmentUpdt {
            get { return __wEntertainmentUpdt; }
            set { Set(() => wEntertainmentUpdt, ref __wEntertainmentUpdt, value); }
        }

        private string __wEatUpdBy;
        public string wEatUpdBy {
            get { return __wEatUpdBy; }
            set { Set(() => wEatUpdBy, ref __wEatUpdBy, value); }
        }

        private string __wEantUpdt;
        public string wEatUpdt {
            get { return __wEantUpdt; }
            set { Set(() => wEatUpdt, ref __wEantUpdt, value); }
        }

        private string __wStayUpdBy;
        public string wStayUpdBy {
            get { return __wStayUpdBy; }
            set { Set(() => wStayUpdBy, ref __wStayUpdBy, value); }
        }

        private string __wStayUpdt;
        public string wStayUpdt {
            get { return __wStayUpdt; }
            set { Set(() => wStayUpdt, ref __wStayUpdt, value); }
        }

        private string __wTravelUpdBy;
        public string wTravelUpdBy {
            get { return __wTravelUpdBy; }
            set { Set(() => wTravelUpdBy, ref __wTravelUpdBy, value); }
        }

        private string __wTravelUpdt;
        public string wTravelUpdt {
            get { return __wTravelUpdt; }
            set { Set(() => wTravelUpdt, ref __wTravelUpdt, value); }
        }

        private string __wShoppingUpdBy;
        public string wShoppingUpdBy {
            get { return __wShoppingUpdBy; }
            set { Set(() => wShoppingUpdBy, ref __wShoppingUpdBy, value); }
        }

        private string __wShoppingUpdt;
        public string wShoppingUpdt {
            get { return __wShoppingUpdt; }
            set { Set(() => wShoppingUpdt, ref __wShoppingUpdt, value); }
        }


        #region public function

        public async void Load_AgentPerference() {
            try {
                IsAgentHabitBusy = true;

                //AgentPerferenceList.Clear();

                GetAgentPreferenceByAgentRp _rp = await __repository.GetAgentPreferenceByAgent(new GetByAgentCodeIn() {
                    pAgentCodeIn = AgentCodeIn
                });

                if (_rp.msg == "OK") {
                    if (_rp != null && _rp.wLst != null) {
                        //GetAgentPreferenceByAgentList = _rp.wLst.ToList();
                        if (_rp.wLst.Count() > 0) {
                            OwnerCodeIn = _rp.wLst.FirstOrDefault().wAgentCodeIn;
                            EatList = _rp.wLst.ToList().Where(x => x.wGroupName.Equals("食")).ToList();
                            if (EatList.Count > 0) {
                                wEatUpdBy = EatList.Select(x => x.wUpdCName).FirstOrDefault();
                                wEatUpdt = EatList.Select(x => x.wGroupLastUpdDt).FirstOrDefault() != null ? EatList.Select(x => x.wGroupLastUpdDt).FirstOrDefault().Value.ToString(ConstantString.STR_DATE) : "";
                            } else {
                                wEatUpdBy = "";
                                wEatUpdt = "";
                            }

                            StayList = _rp.wLst.ToList().Where(x => x.wGroupName.Equals("住")).ToList();
                            if (StayList.Count > 0) {
                                wStayUpdBy = StayList.Select(x => x.wUpdCName).FirstOrDefault();
                                wStayUpdt = StayList.Select(x => x.wGroupLastUpdDt).FirstOrDefault() != null ? StayList.Select(x => x.wGroupLastUpdDt).FirstOrDefault().Value.ToString(ConstantString.STR_DATE) : "";
                            } else {
                                wStayUpdBy = "";
                                wStayUpdt = "";
                            }

                            TravelList = _rp.wLst.ToList().Where(x => x.wGroupName.Equals("行")).ToList();
                            if (TravelList.Count > 0) {
                                wTravelUpdBy = TravelList.Select(x => x.wUpdCName).FirstOrDefault();
                                wTravelUpdt = TravelList.Select(x => x.wGroupLastUpdDt).FirstOrDefault() != null ? TravelList.Select(x => x.wGroupLastUpdDt).FirstOrDefault().Value.ToString(ConstantString.STR_DATE) : "";
                            } else {
                                wTravelUpdBy = "";
                                wTravelUpdt = "";
                            }

                            ShoppingList = _rp.wLst.ToList().Where(x => x.wGroupName.Equals("購")).ToList();
                            if (ShoppingList.Count > 0) {
                                wShoppingUpdBy = ShoppingList.Select(x => x.wUpdCName).FirstOrDefault();
                                wShoppingUpdt = ShoppingList.Select(x => x.wGroupLastUpdDt).FirstOrDefault() != null ? ShoppingList.Select(x => x.wGroupLastUpdDt).FirstOrDefault().Value.ToString(ConstantString.STR_DATE) : "";
                            } else {
                                wShoppingUpdBy = "";
                                wShoppingUpdt = "";
                            }

                            EntertainmentList = _rp.wLst.ToList().Where(x => x.wGroupName.Equals("樂")).ToList();
                            if (EntertainmentList.Count > 0) {
                                wEntertainmentUpdBy = EntertainmentList.Select(x => x.wUpdCName).FirstOrDefault();
                                wEntertainmentUpdt = EntertainmentList.Select(x => x.wGroupLastUpdDt).FirstOrDefault() != null ? EntertainmentList.Select(x => x.wGroupLastUpdDt).FirstOrDefault().Value.ToString(ConstantString.STR_DATE) : "";
                            } else {
                                wEntertainmentUpdBy = "";
                                wEntertainmentUpdt = "";
                            }
                        }
                    } else {
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);


                    }
                } else {
                    // ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                }

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + ex.Message);
            } finally {
                IsAgentHabitBusy = false;
            }
        }

        #endregion

        #region private function

        private void EditPrefrenceData() {
            long _ownCodeIn = 0;
            long.TryParse(OwnerCodeIn, out _ownCodeIn);

            Check_ActionCodeProcess("SEARCH", new ModelBase() {
                bRowID = _ownCodeIn,
                bAgentCodeIn = AgentCodeIn
            }, ViewModelCode.AGENTPREFERENCELST);
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            switch (pFunctionCd) {
                case ViewModelCode.AGENTPREFERENCELST:
                    CreatePage("CRM.Marketing.dll", "CRM.Marketing.View.AgentPreferenceLstView", ViewModelCode.AGENTPREFERENCELST, pParam, pParam.bActionType);
                    break;
            }
        }

        #endregion
    }
}
