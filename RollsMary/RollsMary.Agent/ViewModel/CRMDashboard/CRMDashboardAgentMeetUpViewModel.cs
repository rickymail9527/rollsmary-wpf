using GalaSoft.MvvmLight.Command;
using RollsMary.Agent.AgentService;
using RollsMary.Agent.Service;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;

namespace RollsMary.Agent.ViewModel.CRMDashboard {
    public class CRMDashboardAgentMeetUpViewModel : RollsMary.Agent.ViewModel.UserControls.UcPopUpControlViewModel {

        public override void Cleanup() {
            if (_UcCompAllStatusVM != null) {
                _UcCompAllStatusVM.Cleanup();
            }
            if (__UcTopDateVM != null) {
                __UcTopDateVM.Cleanup();
            }
            if (__UcAgentLabelMDViewModel != null) {
                __UcAgentLabelMDViewModel.Cleanup();
            }

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<CRMDashboardAgentMeetUpViewModel>(TypeKey);
        }

        private IAgentRepository __repository;

        public CRMDashboardAgentMeetUpViewModel(Service.IAgentRepository rp) {
            __repository = rp;
            SearchCommand = new RelayCommand(OnSearchCommand);
        }

        #region getter and setter 
        private string __wAgentCodeIn;
        public string wAgentCodeIn { get { return __wAgentCodeIn; } set { Set(() => wAgentCodeIn, ref __wAgentCodeIn, value); } }

        private UcCompanyViewModel _UcCompAllStatusVM;

        public UcCompanyViewModel UcCompAllStatusVM {
            get {
                if (_UcCompAllStatusVM == null) {
                    _UcCompAllStatusVM = new UcCompanyViewModel();
                    _UcCompAllStatusVM.IsShowCurrCode = false;
                    _UcCompAllStatusVM.IsShowComp = false;
                    _UcCompAllStatusVM.wLocationText = Lang.txtArea;
                    _UcCompAllStatusVM.wCompNo = 0;
                    _UcCompAllStatusVM.wCageCodeIn = "";
                }
                return _UcCompAllStatusVM;
            }
        }

        private UcDateViewModel __UcTopDateVM;

        public UcDateViewModel UcTopDateVM {
            get {
                if (__UcTopDateVM == null) {
                    __UcTopDateVM = new UcDateViewModel();
                    __UcTopDateVM.IsShowDate = false;
                    __UcTopDateVM.IsShowYear = false;
                    __UcTopDateVM.IsShowYearMth = true;
                    if (!String.IsNullOrWhiteSpace(LoginInfo.wPeriodCodeIn)) {
                        var array = LoginInfo.wPeriodCodeIn.Split('_');
                        if (array.Length > 1) {
                            __UcTopDateVM.wYearMth = array[1];
                        }
                    } else {
                        __UcTopDateVM.wYearMth = DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATE_YEARMTH);
                    }
                }
                return __UcTopDateVM;
            }
        }

        private UcAgentLabelMDViewModel __UcAgentLabelMDViewModel;
        public UcAgentLabelMDViewModel UcAgentLabelMDViewModel {
            get {
                if (__UcAgentLabelMDViewModel == null) {
                    __UcAgentLabelMDViewModel = new UcAgentLabelMDViewModel();
                    __UcAgentLabelMDViewModel.wFunctionCd = ViewModelCode.CRMDASH_AGENTMEETUP;
                }
                return __UcAgentLabelMDViewModel;
            }
        }

        private ObservableCollection<GetAgentMeetUpResult> __AgentMeetUpList = new ObservableCollection<GetAgentMeetUpResult>();

        public ObservableCollection<GetAgentMeetUpResult> AgentMeetUpList { get { return __AgentMeetUpList; } set { Set(() => AgentMeetUpList, ref __AgentMeetUpList, value); } }

        public List<Option> MeetUpType {
            get {
                return AgentMeetUpTypeLst.OptionsAll;
            }
        }

        private string __SelectedType = "";
        public string SelectedType {
            get { return __SelectedType; }
            set {
                Set(() => SelectedType, ref __SelectedType, value);
                OnSearchCommand();
            }
        }


        #endregion

        #region Command
        public RelayCommand SearchCommand { get; private set; }

        #endregion Command

        #region Private Function

        private async void OnSearchCommand() {
            try {
                IsBusy = true;
                AgentMeetUpList.Clear();
                GetAgentMeetUpRp rp = await __repository.GetAgentMeetUp(new AgentService.GetAgentMeetUpRt() {
                    pAgentCodeIn = wAgentCodeIn,
                    pType = SelectedType,
                    pYearMth = UcTopDateVM.wYearMth,
                    pCompNo = UcCompAllStatusVM.wCompNo,
                    pLocation = UcCompAllStatusVM.wLocation
                });
                if (rp.wRecordCount > 0) {
                    AgentMeetUpList = new ObservableCollection<GetAgentMeetUpResult>(rp.wLst);
                } else {
                    ShowMessage(Share.Global.Constants.DialogType.Information, Lang.global_msgNoRecord);
                }
            } catch (Exception ex) {
                ShowMessage(Share.Global.Constants.DialogType.Error, ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        #endregion  Private Function

    }
}
