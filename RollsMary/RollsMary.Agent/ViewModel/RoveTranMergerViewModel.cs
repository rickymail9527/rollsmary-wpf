using GalaSoft.MvvmLight.Command;
using RollsMary.Agent.AgentService;
using RollsMary.Agent.Service;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows.Input;

namespace RollsMary.Agent.ViewModel {
    public class RoveTranMergerViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (_UcPagerVM != null) {
                _UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
                _UcPagerVM.Cleanup();
            }
            __spvm.Cleanup();
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<RoveTranMergerViewModel>(TypeKey);
        }

        private AgentRepository _repository = new AgentRepository();
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.ROVETRANMERGER;
            ModuleTitle = Lang.txtRoveTranMerger;
            this.TitleName = Lang.txtRoveTranMerger;
            base.Set_ViewModel();
        }
        public override void Preload() {
            ToMergeRoveData = new ObservableCollection<GetRoveListResult>();
            Run_Base_Command(CommandLst.SearchCommand);
            base.Preload();
        }

        #region Command
        public override void Run_ResetCommand() {
            if (__spvm != null) {
                __spvm.Reset();
            }
            Run_Base_Command(CommandLst.SearchCommand);
            base.Run_ResetCommand();
        }

        public override bool Before_SearchCommand() {
            SearchStr = __spvm.GetSearchStr();

            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            //LoadData();
            SearchStr_Org = __spvm.GetSearchStr();
            _UcPagerVM.PageNum = 1;
            base.Run_SearchCommand();
        }

        private ICommand _removeTran;
        public ICommand removeTran {
            get {
                if (_removeTran == null) {
                    _removeTran = new RelayCommand<object>((param) => RemoveTran(param));
                }
                return _removeTran;
            }
        }
        private ICommand _addTran;
        public ICommand addTran {
            get {
                if (_addTran == null) {
                    _addTran = new RelayCommand<object>((param) => AddTran(param));
                }
                return _addTran;
            }
        }

        private ICommand _chkCommand;
        public ICommand ChkCommand {
            get {
                if (_chkCommand == null) {
                    _chkCommand = new RelayCommand<object>((param) => SetMaster(param));
                }
                return _chkCommand;
            }
        }

        public override bool Before_SaveCommand() {
            if (ToMergeRoveData.FirstOrDefault(m => m.IsMaster == true) == null || ToMergeRoveData.Count < 2) {
                ShowMessage(DialogType.Caution, Lang.global_msgNoRecord);
                return false;
            }

            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            try {
                Save();
                base.Run_SaveCommand();
                //Run_CloseCommand();
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, ex.Message);
            }

        }
        #endregion

        #region Function
        private async void Save() {
            try {
                IsBusy = true;

                var _rtn = await _repository.MergeRoveTran(new MergeRoveTranRt {
                    pMasterRowID = ToMergeRoveData.FirstOrDefault(m => m.IsMaster == true).RowID,
                    pToMergeRowIDs = String.Join(",", ToMergeRoveData.Where(m => m.IsMaster == false).Select(n => n.RowID).ToArray()),
                    bMainCompNo = LoginInfo.wCompMainNo,
                    pUpdBy = base.UpdateUserRid ?? 0
                });

                if (_rtn.msg == "OK") {
                    ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                    LoadData();
                    ToMergeRoveData = new ObservableCollection<GetRoveListResult>();
                } else {
                    ShowMessage(DialogType.Error, Lang.ResourceManager.GetString(_rtn.msg));
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private void SetMaster(object pRecord) {
            var _pR = (pRecord as GetRoveListResult);
            var _curMaster = ToMergeRoveData.FirstOrDefault(m => m.IsMaster == true);

            if (_pR.RowID == _curMaster.RowID) {
                _curMaster.IsMaster = true;
            } else {
                _curMaster.IsMaster = false;
                ToMergeRoveData.Where(m => m.RowID == _pR.RowID).First().IsMaster = true;
                RaisePropertyChanged("ToMergeRoveData");
            }
        }

        private void RemoveTran(object pRecord) {
            try {
                ToMergeRoveData.Remove(pRecord as GetRoveListResult);
                //RoveData.Add(pRecord as GetRoveListResult);

                if (ToMergeRoveData.Count > 0) {
                    ToMergeRoveData.First().IsMaster = true;
                }
                LoadData();

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, ex.Message);
            }
        }

        private void AddTran(object pRecord) {
            try {

                ToMergeRoveData.Add(pRecord as GetRoveListResult);
                RoveData.Remove(pRecord as GetRoveListResult);
                _UcPagerVM.RecordCount--;
                if (ToMergeRoveData.Count == 1) {
                    ToMergeRoveData.First().IsMaster = true;
                }
                //LoadData();

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, ex.Message);
            }
        }

        private ObservableCollection<GetRoveListResult> __RoveData;
        public ObservableCollection<GetRoveListResult> RoveData {
            get { return __RoveData; }
            set {
                Set(() => RoveData, ref __RoveData, value);
                RaisePropertyChanged("RoveData");
            }
        }
        private ObservableCollection<GetRoveListResult> __ToMergeRoveData;
        public ObservableCollection<GetRoveListResult> ToMergeRoveData {
            get { return __ToMergeRoveData; }
            set {
                Set(() => ToMergeRoveData, ref __ToMergeRoveData, value);
                RaisePropertyChanged("ToMergeRoveData");
            }
        }

        private async void LoadData() {

            IsBusy = true;
            try {
                GetRoveListRp _u = await _repository.GetRoveListAsync(
                    new GetRoveListRt {
                        pAgentCodeIn = __spvm.UcAgentCodeVM.wAgentCodeIn ?? string.Empty,
                        pIsBlacklist = Convert.ToChar(__spvm.wCheckBox1),
                        pCompNo = Convert.ToInt32(__spvm.UcList1VM.Key),
                        pFDate = __spvm.UcDateTimePeriodVM.wFmDate,
                        pTDate = __spvm.UcDateTimePeriodVM.wToDate,
                        pCustCName = __spvm.wText1,
                        pCountry = __spvm.wText2,
                        pSourceOfFund = __spvm.UcList2VM.Key,
                        bPageNum = _UcPagerVM.PageNum,
                        bPageSize = _UcPagerVM.PageSize,
                        pRowID = 0
                    });

                if (_u.msg.Equals("OK") && _u.wRecordCount > 0) {
                    RoveData = new ObservableCollection<GetRoveListResult>(_u.wLst.Where(m => !ToMergeRoveData.Select(n => n.RowID).Contains(m.RowID)));
                    _UcPagerVM.RecordCount = (_u.wLst.Select(s => s.wRecordCount).FirstOrDefault() ?? 0) - ToMergeRoveData.Count;

                    if (__spvm != null) {
                        __spvm.ShowShortSearchPanel();
                    }
                } else {
                    _UcPagerVM.RecordCount = 0;
                    RoveData = new ObservableCollection<GetRoveListResult>();
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }

            } catch (Exception ex) {

                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }

        }


        #endregion

        #region UC

        //Search Panel Binding
        private SearchPanelViewModel __spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (__spvm == null) {
                    __spvm = new SearchPanelViewModel(this.FunctionCd);
                    __spvm.SearchPanelModel = new List<SearchPanelModel>();
                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pControl = SearchControl.AgentCode,
                            pSeq = 1,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pText_Text = Lang.txtAgentCode
                        });
                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pControl = SearchControl.DateTimePeriod,
                            pSeq = 2,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pDatePeriod_IsShowTime = false,
                            pDatePeriod_txtDatePeriod = Lang.wTransactionDate
                        });
                    __spvm.UcDateTimePeriodVM.IsShowTime = false;
                    __spvm.UcDateTimePeriodVM.IsShowDateShift = false;
                    __spvm.UcDateTimePeriodVM.IsShowSecond = false;
                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pControl = SearchControl.Text1,
                            pSeq = 3,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pText_Text = Lang.txtCustomer
                        });
                    List<Option> _lst = new List<Option>();
                    foreach (CountryCodeModel code in Share.Global.OptionLst.CRMCountryLst.Countries)
                        _lst.Add(new Option { Key = code.wCountryCode, Title = code.wCName });
                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pControl = SearchControl.Text2,
                            pSeq = 4,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pText_Text = Lang.wCountry
                        });
                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pControl = SearchControl.UcList1,
                            pSeq = 5,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pUcList_ItemListName = Lang.wComp,
                            pUcList_ItemList = Share.Global.OptionLst.CompanyLst.OptionsAll,
                            pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                            pUcList_ShowType = UcListShowType.ComboBox
                        });
                    __spvm.UcList1VM.SelectedValue = LoginInfo.wCompNo.ToString();
                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pControl = SearchControl.UcList2,
                            pSeq = 6,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pUcList_ItemListName = Lang.wSourceOfFund,
                            pUcList_ItemList = Share.Global.OptionLst.SourceOfFundOptionLst.OptionsAll,
                            pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                            pUcList_ShowType = UcListShowType.ListBox
                        });
                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pControl = SearchControl.CheckBox1,
                            pVisibility = true,
                            pSeq = 7,
                            pParentPanel = ParentPanel.NormalPanel,
                            pCheckBox_Text = Lang.tBlackList
                        });
                }
                return __spvm;
            }
        }

        private UcPagerViewModel _UcPagerVM;

        public UcPagerViewModel UcPagerVM {
            get {
                if (_UcPagerVM == null) {
                    _UcPagerVM = new UcPagerViewModel();
                    _UcPagerVM.PageSize = 16;
                    _UcPagerVM.PageNum = 1;
                    _UcPagerVM.PropertyChanged += _UcPagerVM_PropertyChanged;
                }
                return _UcPagerVM;
            }
        }

        void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                    if (SearchStr_Org != __spvm.GetSearchStr()) {
                        Run_Base_Command(CommandLst.SearchCommand);
                    } else {
                        LoadData();
                    }
                    break;
            }
        }
        #endregion

    }

}
