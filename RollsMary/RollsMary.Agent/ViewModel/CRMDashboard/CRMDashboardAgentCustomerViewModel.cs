using GalaSoft.MvvmLight.Command;
using RollsMary.Agent.AgentService;
using RollsMary.Agent.Model;
using RollsMary.Agent.View;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows.Input;

namespace RollsMary.Agent.ViewModel.CRMDashboard {
    public class CRMDashboardAgentCustomerViewModel : RollsMary.Agent.ViewModel.UserControls.UcPopUpControlViewModel {

        public override void Cleanup() {
            if (__UcPagerVM != null) {
                __UcPagerVM.PropertyChanged -= __UcPagerVM_PropertyChanged;
                __UcPagerVM.Cleanup();
            }

            if (__spvmV2 != null) {

                __spvmV2.Cleanup();
            }


            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<CRMDashboardAgentAchieveViewModel>(TypeKey);
        }

        #region private properties
        private Service.IAgentRepository __repository;

        public RelayCommand ShowFilterCommand { get; private set; }
        public RelayCommand SearchCommand { get; private set; }

        #endregion

        //Constructor
        public CRMDashboardAgentCustomerViewModel(Service.IAgentRepository pRepository) {
            __repository = pRepository;

            ShowFilterCommand = new RelayCommand(ShowFilter);
            SearchCommand = new RelayCommand(OnSearchCommand);
        }

        #region getter and setter

        private SearchPanelV2ViewModel __spvmV2;
        public SearchPanelV2ViewModel SearchPanelV2VM {
            get {
                if (__spvmV2 == null) {
                    __spvmV2 = new SearchPanelV2ViewModel("GetCustomerAgentCodeIn_MDD");
                }
                return __spvmV2;
            }
        }
        //Pass from CRMDashboardViewModel
        private string __AgentCodeIn;
        public string AgentCodeIn { get { return __AgentCodeIn; } set { Set(() => AgentCodeIn, ref __AgentCodeIn, value); } }

        private ObservableCollection<GetCustomerAgentCodeIn_MDDResult> __customerList;
        public ObservableCollection<GetCustomerAgentCodeIn_MDDResult> CustomerList {
            get { return __customerList; }
            set { Set(() => CustomerList, ref __customerList, value); }
        }

        private UcPagerViewModel __UcPagerVM;

        public UcPagerViewModel UcPagerVM {
            get {
                if (__UcPagerVM == null) {
                    __UcPagerVM = new UcPagerViewModel();
                    __UcPagerVM.PageSize = 4;
                    __UcPagerVM.PageNum = 1;
                    __UcPagerVM.UseNewStyle = true;
                    __UcPagerVM.PropertyChanged += __UcPagerVM_PropertyChanged;
                }
                return __UcPagerVM;
            }
        }

        private bool __IsCustomerBusy;

        public bool IsCustomerBusy {
            get {
                return __IsCustomerBusy;
            }
            set {
                Set(() => IsCustomerBusy, ref __IsCustomerBusy, value);
                Variable.TypeKeyIsBusyDict[this.TypeKey] = value;
                TypeKey = TypeKey;
                Variable.OnGlobalPropertyChanged(Variable.Type.TypeKeyIsBusy.ToString());
            }
        }

        private bool __IsShowCustomerFilter = false;
        public bool IsShowCustomerFilter { get { return __IsShowCustomerFilter; } set { Set(() => IsShowCustomerFilter, ref __IsShowCustomerFilter, value); } }

        private ICommand _editPreference;

        public ICommand editPreference {
            get {
                if (_editPreference == null) {
                    _editPreference = new RelayCommand<object>((param) => EditPrefrenceData(param));
                }
                return _editPreference;
            }
        }

        private ICommand _editCustomer;

        public ICommand EditCustomer {
            get {
                if (_editCustomer == null) {
                    _editCustomer = new RelayCommand<object>((param) => EditCustomerData(param));
                }
                return _editCustomer;
            }
        }

        #endregion

        #region private function

        public void ShowFilter() {

            IsShowCustomerFilter = !IsShowCustomerFilter;
        }

        public void OnSearchCommand() {

            UcPagerVM.PageNum = 1;
        }


        private void __UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                    LoadCustomer();
                    break;
            }
        }

        private async void LoadCustomer() {
            try {
                IsCustomerBusy = true;
                GetCustomerAgentCodeIn_MDDRp _Rp = await __repository.GetCustomerAgentCodeIn_MDD(new GetCustomerAgentCodeIn_MDDRt {
                    pAgentCodeIn = AgentCodeIn,
                    pConditionXML = SearchPanelV2VM.GetSearchXML(),
                    bPageNum = UcPagerVM.PageNum,
                    bPageSize = UcPagerVM.PageSize
                });
                if (_Rp.msg == "OK") {
                    CustomerList = new ObservableCollection<GetCustomerAgentCodeIn_MDDResult>(_Rp.wLst);
                    UcPagerVM.RecordCount = CustomerList.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                    //UcPagerVM.RecordCount = 1;
                } else {
                    ShowMessage(Share.Global.Constants.DialogType.Error, Lang.global_msgError + "\n" + _Rp.msg);
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _ex.Message);
            } finally {
                IsCustomerBusy = false;
            }
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            switch (pFunctionCd) {

                case ViewModelCode.AGENTPREFERENCELST:
                    CreatePage("CRM.Marketing.dll", "CRM.Marketing.View.AgentPreferenceLstView", ViewModelCode.AGENTPREFERENCELST, pParam, pParam.bActionType);
                    break;
                case ViewModelCode.CUSTOMERLST:
                    CreatePage(typeof(CustomerDtlView).Module.Name, typeof(CustomerDtlView).FullName, ViewModelCode.CUSTOMERDTL, pParam, pParam.bActionType);
                    break;
            }
        }

        private void EditPrefrenceData(object pRecord) {
            var obj = (GetCustomerAgentCodeIn_MDDResult)pRecord;

            Check_ActionCodeProcess("SEARCH", new ModelBase() {
                bRowID = obj.RowID ?? 0,
                bAgentCodeIn = AgentCodeIn
            }, ViewModelCode.AGENTPREFERENCELST);
        }

        private void EditCustomerData(object param) {
            Check_ActionCodeProcess("EDIT", new EditCustomerMessage() { RowId = ((GetCustomerAgentCodeIn_MDDResult)param).RowID ?? 0, bActionType = ActionType.EDIT }, ViewModelCode.CUSTOMERLST);
        }
        #endregion
    }
}
