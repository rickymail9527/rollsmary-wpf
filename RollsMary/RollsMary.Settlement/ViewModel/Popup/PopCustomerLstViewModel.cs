using GalaSoft.MvvmLight.Command;
using RollsMary.Base.ViewModel;
using RollsMary.Settlement.Service;
using RollsMary.Settlement.SettlementService;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Windows.Input;

namespace RollsMary.Settlement.ViewModel.Popup {
    public class PopCustomerLstViewModel : ViewModelBase {

        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PopCustomerLstViewModel>(TypeKey);
        }

        #region private properties
        private ISettlementRepository __repository;

        #endregion

        public PopCustomerLstViewModel() {
            __repository = new SettlementRepository();
        }

        #region Command
        private ICommand _getCustomerCommand;
        public ICommand GetCustomerCommand {
            get {
                if (_getCustomerCommand == null) {
                    _getCustomerCommand = new RelayCommand(() => OnGetCustomerCommand());
                }
                return _getCustomerCommand;
            }
        }

        private RelayCommand __SubmitCommand;
        public RelayCommand SubmitCommand {
            get {
                return __SubmitCommand ??
                       (__SubmitCommand =
                           new RelayCommand(() => SubmitData())
                       );
            }
        }

        private RelayCommand __CancelCommand;
        public RelayCommand CancelCommand {
            get {
                return __CancelCommand ??
                       (__CancelCommand =
                           new RelayCommand(() => PopupClose(false))
                       );
            }
        }
        #endregion

        #region Getters and Setters
        //Search Text
        private List<GetCustomerByAgentCodeInResult> __customerLst;
        private List<GetCustomerByAgentCodeInResult> __customerTempList;
        public List<GetCustomerByAgentCodeInResult> CustomerLst { get { return __customerLst; } set { Set(() => CustomerLst, ref __customerLst, value); } }

        private GetCustomerByAgentCodeInResult __selectedCustomer;
        public GetCustomerByAgentCodeInResult SelectedCustomer {
            get { return __selectedCustomer; }
            set { Set(() => SelectedCustomer, ref __selectedCustomer, value); }
        }

        private string __wPerviousSearchText = "";

        private string _wSearchText;
        public string wSearchText {
            get { return _wSearchText; }
            set {
                Set(() => wSearchText, ref _wSearchText, value);
            }
        }
        #endregion

        #region public function
        public override void Preload() {
            if (ParamIn != null) {
                string _agentCodeIn = ParamIn.bData.ToString();

                if (!string.IsNullOrEmpty(_agentCodeIn)) {
                    LoadData(_agentCodeIn);
                }
            }

            base.Preload();
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.POPUPCUSTOMER;
            ModuleTitle = "";
            TitleName = "";

            base.Set_ViewModel();
        }


        #endregion

        #region private function
        private void OnGetCustomerCommand() {
            if (__wPerviousSearchText == wSearchText) {
                return;
            }
            if (!string.IsNullOrEmpty(wSearchText)) {
                CustomerLst = __customerTempList.Where(c => c.wCustCName.Contains(wSearchText)).ToList();

                __wPerviousSearchText = wSearchText;
            } else {
                CustomerLst = __customerTempList;
            }
        }

        private void SubmitData() {
            if (SelectedCustomer != null) {
                ParamOut = new ModelBase() { bData = SelectedCustomer };
                Run_CloseCommand(PopupResultType.Success);
            } else {
                Run_CloseCommand(PopupResultType.Cancel);
            }
        }

        public async void LoadData(string _agentCodeIn) {
            try {
                IsBusy = true;

                GetCustomerByAgentCodeInRp _rp = new GetCustomerByAgentCodeInRp();

                _rp = await __repository.GetCustomerByAgentCodeIn(new GetCustomerByAgentCodeInRt() {
                    pAgentCodeIn = _agentCodeIn
                });

                if (_rp != null && _rp.m_lst != null && _rp.m_lst.Count() > 0) {
                    __customerTempList = new List<GetCustomerByAgentCodeInResult>(_rp.m_lst);

                    CustomerLst = __customerTempList;
                } else {
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }
            } catch (Exception _ex) {
                throw _ex;
            } finally {
                IsBusy = false;
            }
        }
        #endregion
    }
}