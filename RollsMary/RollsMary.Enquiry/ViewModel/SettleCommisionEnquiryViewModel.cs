using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Enquiry.EnquiryService;
using RollsMary.Enquiry.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Windows;

namespace RollsMary.Enquiry.ViewModel {
    public class SettleCommisionEnquiryViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm         
            if (_spvm != null) {
                _spvm.Cleanup();
            }
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<SettleCommisionEnquiryViewModel>(TypeKey);
        }

        #region private properties
        private IEnquiryRepository _repository;
        private LastDataGridSortingModel __lastSorting = new LastDataGridSortingModel();
        #endregion

        #region Constructor
        public SettleCommisionEnquiryViewModel(IEnquiryRepository pRepository) {
            _repository = pRepository;
            ShowDtl_Command = new RelayCommand<GetSettleItemSetSummary_ByAgentCodeInResult>(OnShowDtl_Command);
        }
        #endregion

        #region getters and setters
        //Search Panel Binding
        private SearchPanelViewModel _spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (_spvm == null) {
                    _spvm = new SearchPanelViewModel(this.FunctionCd);
                    _spvm.SearchPanelModel = new List<Base.Model.SearchPanelModel>();
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Text1, pSeq = 1, pText_Text = Lang.wYearMth, pVisibility = true, pParentPanel = ParentPanel.AdvPanel });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.AgentCode, pSeq = 2, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    _spvm.UcAgentCodeVM.wAgentCodeText = Lang.global_txtAgent;
                    _spvm.UcAgentCodeVM.IsShowAgentRemark = false;

                    SetInitSearchPanel();
                }
                return _spvm;
            }
        }

        private AuthorizedModel __Authorized = null;

        private bool __IsShowIconOpen = false;

        private ObservableCollection<GetSettleItemSetSummary_ByAgentCodeInResult> _SettleCommEnquiryLst;
        public ObservableCollection<GetSettleItemSetSummary_ByAgentCodeInResult> SettleCommEnquiryLst {
            get {
                return _SettleCommEnquiryLst;
            }
            set {
                Set(() => SettleCommEnquiryLst, ref _SettleCommEnquiryLst, value);
            }
        }
        #endregion

        #region ICommand
        public RelayCommand<GetSettleItemSetSummary_ByAgentCodeInResult> ShowDtl_Command { get; set; }
        #endregion

        #region public function
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.SETTLECOMMISIONENQUIRY;
            ModuleTitle = "SettleCommisionEnquiry";
            TitleName = Lang.typeSETTLECOMMISIONENQUIRY_Core;
            base.Set_ViewModel();
        }
        //public override void Preload() {
        //    Run_Base_Command(CommandLst.SearchCommand);
        //    base.Preload();
        //}
        public override void Run_ResetCommand() {
            if (_spvm != null) {
                _spvm.Reset();
                SetInitSearchPanel();
            }
            Run_Base_Command(CommandLst.SearchCommand);
            base.Run_ResetCommand();
        }

        public override void Run_SearchCommand() {
            SearchStr = _spvm.GetSearchStr();
            __PageAgentCodeIn = _spvm.UcAgentCodeVM.wAgentCodeIn;
            base.Run_SearchCommand();
            LoadData();
        }

        //public override bool Before_SearchCommand() {
        //    SearchStr = _spvm.GetSearchStr();
        //    __PageAgentCodeIn = _spvm.UcAgentCodeVM.wAgentCodeIn;

        //    return base.Before_SearchCommand();
        //}

        public override void Run_ListViewExportCommand(object pDataGridView) {
            base.Run_DataGridViewExportCommand(pDataGridView);
        }

        private bool __IsShowOpen = false;
        public bool IsShowOpen {
            get { return __IsShowOpen; }
            set { Set(() => IsShowOpen, ref __IsShowOpen, value); }
        }
        private Visibility __ShowVisibility = Visibility.Collapsed;
        public Visibility ShowVisibility { get { return __ShowVisibility; } set { Set(() => ShowVisibility, ref __ShowVisibility, value); } }

        #endregion


        #region private function

        //Share.Global.OptionLst.CurrCodeLst.Options
        private async void LoadData() {
            try {
                IsBusy = true;
                GetSettleItemSetSummary_ByAgentCodeInRt _rt = new GetSettleItemSetSummary_ByAgentCodeInRt() {
                    pYearMth = SearchPanelVM.wText1,
                    pAgentCodeIn = SearchPanelVM.UcAgentCodeVM.wAgentCodeIn ?? "",
                    pLineGrp = LoginInfo.wLineGrp  //20170511 R#30577 加上wLineGrp處理
                };
                GetSettleItemSetSummary_ByAgentCodeInRp _rp = await _repository.GetSettleItemSetSummary_ByAgentCodeIn(_rt);
                if (_rp.msg == "OK" && _rp.wRecordCount > 0) {
                    Dictionary<string, List<GetSettleItemSetSummary_ByAgentCodeInResult>> _dict = new Dictionary<string, List<GetSettleItemSetSummary_ByAgentCodeInResult>>();
                    foreach (var item in _rp.wLst) {
                        if (_dict.ContainsKey(item.wCurrCode)) {
                            _dict[item.wCurrCode].Add(item);
                        } else {
                            _dict.Add(item.wCurrCode, new List<GetSettleItemSetSummary_ByAgentCodeInResult>() { item });
                        }
                    }
                    List<GetSettleItemSetSummary_ByAgentCodeInResult> _stlCommlst = new List<GetSettleItemSetSummary_ByAgentCodeInResult>();
                    foreach (KeyValuePair<string, List<GetSettleItemSetSummary_ByAgentCodeInResult>> _itemLst in _dict) {
                        GetSettleItemSetSummary_ByAgentCodeInResult _stlCommResult = new GetSettleItemSetSummary_ByAgentCodeInResult();
                        _stlCommResult.wCurrCode = SysInfo.CurrencyList.Find(r => r.wCurrCode == _itemLst.Key).wCName;
                        _stlCommResult.SettleCommDtlLst = new ObservableCollection<GetSettleItemSetSummary_ByAgentCodeInResult>(_itemLst.Value);
                        _stlCommlst.Add(_stlCommResult);
                    }

                    SettleCommEnquiryLst = new ObservableCollection<GetSettleItemSetSummary_ByAgentCodeInResult>(_stlCommlst);
                } else {
                    if (SettleCommEnquiryLst != null) {
                        SettleCommEnquiryLst.Clear();
                    }
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }

            } catch (Exception ex) {

                throw ex;
            } finally {

                IsBusy = false;
            }
        }

        private void SetInitSearchPanel() {
            SearchPanelVM.wText1 = DateTime.UtcNow.ToString("yyyyMM"); //LoginInfo.wInputDate.Value.AddMonths(-1).ToString(ConstantString.STR_DATE_YEARMTH);
        }

        private void OnShowDtl_Command(GetSettleItemSetSummary_ByAgentCodeInResult obj) {

            obj.IsShowOpen = !obj.IsShowOpen;
            if (obj.IsShowOpen) {
                obj.ShowVisibility = Visibility.Visible;
            } else {
                obj.ShowVisibility = Visibility.Collapsed;
            }


        }
        #endregion
    }
}
