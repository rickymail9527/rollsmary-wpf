using GalaSoft.MvvmLight.Command;
using Microsoft.Win32;
using Newtonsoft.Json;
using RollsMary.Agent.AgentService;
using RollsMary.Agent.Service;
using RollsMary.Agent.View;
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
using System.IO;
using System.Linq;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Input;

namespace RollsMary.Agent.ViewModel {
    /// <summary>
    /// RollsMary > 戶口 > 巨額報表管理
    /// </summary>
    public class RoveLstViewModel : ViewModelBase {

        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (_UcPagerVM != null) {
                _UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
                _UcPagerVM.Cleanup();
            }
            __spvm.Cleanup();
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<RoveLstViewModel>(TypeKey);
        }

        #region private properties
        private IAgentRepository _repository;
        #endregion private properties


        public RoveLstViewModel(IAgentRepository pRepository) {
            _repository = pRepository;
            LoadRoveCountryMapping();
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.ROVELST;
            ModuleTitle = "ROVELST";
            TitleName = Lang.typeROVELST_Core;
            base.Set_ViewModel();

        }


        public override void Preload() {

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
            __PageAgentCodeIn = __spvm.UcAgentCodeVM.wAgentCodeIn;
            SearchStr = __spvm.GetSearchStr();

            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            SearchStr_Org = __spvm.GetSearchStr();
            LoadRoveData();

            base.Run_SearchCommand();
        }

        public override void Run_AddCommand() {

            try {
                ModelBase _param = new ModelBase() { bData = new GetRoveDtlListResult(), bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.ROVEDTL };
                CreatePage(typeof(RoveDtlView).Module.Name, typeof(RoveDtlView).FullName, _param.bFunctionCd, _param, _param.bActionType);

            } catch (Exception ex) {
                throw ex;
            }
        }

        public override void Run_PrintCommand() {
            try {
                PrintPDF();

                base.Run_PrintCommand();
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, ex.Message);
            }

        }

        //Grid Command
        private ICommand _editGrid;
        public ICommand editGrid {
            get {
                if (_editGrid == null) {
                    _editGrid = new RelayCommand<object>((param) => EditData(param));
                }
                return _editGrid;
            }
        }

        private ICommand _selectionChangedCommand;
        public ICommand SelectionChangedCommand {
            get {
                if (_selectionChangedCommand == null) {
                    _selectionChangedCommand = new RelayCommand<GetRoveListResult>((param) => OnSelectionChangedCommand(param));
                }
                return _selectionChangedCommand;
            }
        }

        private ICommand _mergeData;
        public ICommand mergeData {
            get {
                if (_mergeData == null) {
                    _mergeData = new RelayCommand<object>((param) => MergeData());
                }
                return _mergeData;
            }
        }

        private ICommand __CheckAllCommand;
        public ICommand CheckAllCommand {
            get {
                if (__CheckAllCommand == null) {
                    __CheckAllCommand = new RelayCommand(() => OnCheckAllCommand());
                }
                return __CheckAllCommand;
            }
        }

        private ICommand __UncheckAllCommand;
        public ICommand UncheckAllCommand {
            get {
                if (__UncheckAllCommand == null) {
                    __UncheckAllCommand = new RelayCommand(() => OnUncheckAllCommand());
                }
                return __UncheckAllCommand;
            }
        }

        #endregion


        #region VisReturnPanel
        private Visibility _visDtlPanel = Visibility.Collapsed;
        public Visibility VisDtlPanel {
            get {
                return _visDtlPanel;
            }
            set {
                Set(() => VisDtlPanel, ref _visDtlPanel, value);
            }

        }
        #endregion

        #region Data Binding

        private bool _IsReturnBusy = false;
        public bool IsReturnBusy {
            get { return _IsReturnBusy; }
            set { Set(() => IsReturnBusy, ref _IsReturnBusy, value); }
        }

        private GetRoveListResult _rove;
        public GetRoveListResult Rove {
            get { return this._rove; }
            set {
                Set(() => Rove, ref _rove, value);
            }
        }

        private List<GetRoveListResult> __oRoveData;

        private ObservableCollection<GetRoveListResult> __RoveData;
        public ObservableCollection<GetRoveListResult> RoveData {
            get { return __RoveData; }
            set { Set(() => RoveData, ref __RoveData, value); }
        }


        private ObservableCollection<GetRoveDtlListResult> __RoveDtlData;
        public ObservableCollection<GetRoveDtlListResult> RoveDtlData {
            get { return __RoveDtlData; }
            set { Set(() => RoveDtlData, ref __RoveDtlData, value); }
        }

        #endregion


        #region Function

        private async Task<bool> UpdateRoveStatus() {
            List<GetRoveListResult> RoveLst = new List<GetRoveListResult>(__oRoveData.Where(m => m.wIsSelected == true).ToList());

            foreach (var _r in RoveLst) {
                _r.wStatus = 'C';
            }

            SetBaseRp _rp = await _repository.SetRoveTran(new SetRoveTranRt {
                pRoveTranData = RoveLst.ToArray(),
                pUpdBy = UpdateUserRid,
                bActionType = 'U'
            });

            return _rp.msg == "OK";
        }

        private void LoadRoveCountryMapping() {
            IsBusy = true;
            try {
                GetRoveCountryMappingRp _u = _repository.GetRoveCountryMapping();
                List<Option> _tmpLst = new List<Option>();
                foreach (GetRoveCountryMappingResult result in _u.wLst)
                    _tmpLst.Add(new Option { Key = result.wCountryCode, Title = result.wName });
                SysInfo.RoveCountryMapping = _tmpLst;
            } catch (Exception ex) {
                throw ex;
            }
        }

        private void LoadPagedData() {
            if (__oRoveData != null) {
                RoveData = new ObservableCollection<GetRoveListResult>(
                    __oRoveData.Skip(UcPagerVM.PageSize * (UcPagerVM.PageNum - 1)).Take(UcPagerVM.PageSize));
            }
        }

        private async void LoadRoveData() {
            VisDtlPanel = Visibility.Collapsed;

            IsBusy = true;
            try {
                GetRoveListRp _u = await _repository.GetRoveListAsync(
                    new GetRoveListRt {
                        pAgentCodeIn = __spvm.UcAgentCodeVM.wAgentCodeIn ?? string.Empty,
                        pIsBlacklist = Convert.ToChar(__spvm.wCheckBox1),
                        pCompNo = __spvm.UcCompanyVM.wCompNo,
                        pFDate = __spvm.UcDateTimePeriodVM.wFmDate,
                        pTDate = __spvm.UcDateTimePeriodVM.wToDate,
                        pCustCName = __spvm.wText1,
                        pCountry = __spvm.UcList3VM.Key,
                        pSourceOfFund = __spvm.UcList2VM.Key,
                        bPageNum = 1,
                        bPageSize = int.MaxValue,
                        pRowID = 0
                    });

                if (_u.msg.Equals("OK") && _u.wRecordCount > 0) {
                    __oRoveData = new List<GetRoveListResult>(_u.wLst);
                    _UcPagerVM.RecordCount = _u.wLst.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                    _UcPagerVM.PageNum = 1;

                    if (__spvm != null) {
                        __spvm.ShowShortSearchPanel();
                    }
                } else {
                    _UcPagerVM.RecordCount = 0;
                    __oRoveData = new List<GetRoveListResult>();
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }

            } catch (Exception ex) {

                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }

        }

        private async void LoadRoveDtlData() {


            IsBusy = true;
            try {


                GetRoveDtlListRp _u = await _repository.GetRoveDtlListAsync(new GetRoveDtlListRt { pTranNo = Rove.wTranNo });

                if (_u.msg.Equals("OK") && _u.wRecordCount > 0) {

                    RoveDtlData = new ObservableCollection<GetRoveDtlListResult>(_u.wLst);

                    VisDtlPanel = Visibility.Visible;
                } else {
                    RoveDtlData = new ObservableCollection<GetRoveDtlListResult>(_u.wLst);
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    VisDtlPanel = Visibility.Collapsed;
                }

            } catch (Exception ex) {

                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }

        }

        void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                    //LoadRoveData();
                    if (SearchStr_Org != __spvm.GetSearchStr()) {
                        Run_Base_Command(CommandLst.SearchCommand);
                    } else {
                        LoadPagedData();
                    }
                    break;
            }
        }

        private void EditData(object pRecord) {
            try {
                GetRoveListResult rove = pRecord as GetRoveListResult;
                ModelBase _param = new ModelBase() { bData = rove, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.ROVEDTL, bRowID = rove.RowID };

                CreatePage(typeof(RoveDtlView).Module.Name, typeof(RoveDtlView).FullName, _param.bFunctionCd, _param, _param.bActionType);

            } catch (Exception ex) {
                throw ex;
            }
        }

        private void OnSelectionChangedCommand(GetRoveListResult g) {
            try {
                Rove = g;
                if (Rove != null)
                    LoadRoveDtlData();
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, ex.Message);
            }
        }

        private void MergeData() {
            try {
                ModelBase _param = new ModelBase() { bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.ROVETRANMERGER };

                CreatePage(typeof(RoveDtlView).Module.Name, typeof(RoveTranMergerView).FullName, _param.bFunctionCd, _param, _param.bActionType);

            } catch (Exception ex) {
                throw ex;
            }
        }

        private void OnCheckAllCommand() {
            foreach (var _r in __oRoveData) {
                _r.wIsSelected = true;
            }

            _UcPagerVM.PageNum = 1;
        }

        private void OnUncheckAllCommand() {
            foreach (var _r in __oRoveData) {
                _r.wIsSelected = false;
            }
            _UcPagerVM.PageNum = 1;
        }

        private async void PrintPDF() {
            IsBusy = true;

            try {
                List<GetRoveListResult> RoveLst = new List<GetRoveListResult>(__oRoveData.Where(m => m.wIsSelected == true).ToList());
                List<GetRoveListResult> _toUpdateLst = new List<GetRoveListResult>();

                foreach (var _r in RoveLst) {
                    if (_r.wStatus == 'O') {
                        _toUpdateLst.Add(_r);
                        _r.wStatus = 'C';
                    }
                }

                SetBaseRp _rp = await _repository.SetRoveTran(new SetRoveTranRt {
                    pRoveTranData = _toUpdateLst.ToArray(),
                    pUpdBy = UpdateUserRid,
                    bActionType = 'U'
                });

                if (_rp.msg == "OK" || _toUpdateLst.Count() == 0) {
                    List<object> selected = RoveLst.Select(s => new { s.RowID, s.wCompNo }).ToList<object>();

                    string strExt = "";
                    strExt = String.Format("pReport={0}&pRowID={1}",
                            "BATCHROVERPT", JsonConvert.SerializeObject(selected));

                    Call_ActiveReport(strExt, base.FunctionCd);

                } else {
                    ShowMessage(DialogType.Error, _rp.msg);

                    Run_SearchCommand();

                }
            } catch (Exception ex) {
                Run_SearchCommand();
                throw ex;
            }
        }
        private async void Call_ActiveReport(string pParam, string pFunctionCd = null, int filterRowNumber = 0) {
            try {
                GenAccessTokenRp _rp = await _repository.GenAccessToken(pParam);
                if (_rp == null) return;
                if (_rp.msg == ConstantString.STR_OK) {
                    GetActiveRptRp _grp = await _repository.GetActiveReport(_rp.bToken);
                    if (_grp.msg == "OK") {
                        if (_grp.pData == null || _grp.pData.Length == 0)
                            throw new Exception(Lang.global_msgNoRecord);

                        var dialog = new SaveFileDialog {
                            FileName = "RoveReports_" + DateTime.Now.ToString("yyyy_MM_dd_HH_mm_ss"),
                            DefaultExt = ".zip",
                            Filter = string.Format("{0}|*.{0}|{1} (*.*)|*.*", "zip", Lang.txtAllFiles),
                            FilterIndex = 1
                        };
                        if (dialog.ShowDialog() ?? false) {
                            try {
                                MemoryStream _ms = new MemoryStream(_grp.pData);
                                using (var stream = dialog.OpenFile()) {
                                    var writer = new BinaryWriter(stream);
                                    writer.Write(_ms.ToArray());
                                }

                            } catch (Exception ex) {
                                ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + ex.Message);
                            }
                            ShowMessage(DialogType.Information, Lang.global_msgSuccess);

                        }

                        Run_SearchCommand();

                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _grp.msg);

                        Run_SearchCommand();
                    }

                }
            } catch (Exception ex) {
                Run_SearchCommand();

                throw ex;
            }
        }

        #endregion

        #region UC

        private UcPagerViewModel _UcPagerVM;

        public UcPagerViewModel UcPagerVM {
            get {
                if (_UcPagerVM == null) {
                    _UcPagerVM = new UcPagerViewModel();
                    _UcPagerVM.PropertyChanged += _UcPagerVM_PropertyChanged;
                }
                return _UcPagerVM;
            }
            set { }
        }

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
                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pControl = SearchControl.UcList3,
                            pSeq = 4,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pUcList_ItemListName = Lang.wCountry,
                            pUcList_ItemList = Share.Global.OptionLst.RoveCountryMappingOptLst.OptionsAll,
                            pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                            pUcList_ShowType = UcListShowType.ComboBox
                        });
                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pControl = SearchControl.Company,
                            pSeq = 5,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pIsCompanyAll = true,
                            pCompIsShowAllCompany = true,
                            pCompIsShowLocation = false,
                            pCompIsShowCurrCode = false
                            //pUcList_ItemListName = Lang.wComp,
                            //pUcList_ItemList = Share.Global.OptionLst.CompanyLst.OptionsAll,
                            //pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                            //pUcList_ShowType = UcListShowType.ComboBox
                        });
                    //__spvm.UcList1VM.SelectedValue = LoginInfo.wCompNo.ToString();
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
                            pVisibility = false,
                            pSeq = 7,
                            pParentPanel = ParentPanel.NormalPanel,
                            pCheckBox_Text = Lang.tBlackList
                        });
                }
                return __spvm;
            }
        }



        #endregion
    }


}
