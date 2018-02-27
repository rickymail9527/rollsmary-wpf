using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Settlement.Service;
using RollsMary.Settlement.SettlementService;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.ComponentModel;
using System.Linq;
using System.Windows.Input;

namespace RollsMary.Settlement.ViewModel {
    /// <summary>
    /// 版面：出糧管理、綜合出糧管理 -> 管理
    /// </summary>
    public class SettleTranAdminModeViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        public override void Cleanup() {
            if (_UcPagerVM != null) {
                _UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
            }
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<SettleTranAdminModeViewModel>(TypeKey);
        }

        private ISettlementRepository _repository;
        public SettleTranAdminModeViewModel(ISettlementRepository repository) {
            _repository = repository;
        }


        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.SETTLETRANADMINMODE;
            ModuleTitle = Lang.typeSETTLETRANADMINMODE_Core;
            TitleName = Lang.typeSETTLETRANADMINMODE_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {
            SetInitSearchPanel();
            Set_CommandEnable(CommandLst.SaveCommand, true);
            Set_CommandEnable(CommandLst.SearchCommand, true);
            Set_CommandEnable(CommandLst.ResetCommand, true);

            //ViewModelBase b = new ViewModelBase();
            //b.Check_ActionCodeProcess("SettleTranAdminMode",new ModelBase(), "SETTLETRANADMINMODE");

            //Run_Base_Command(CommandLst.SearchCommand);
            base.Preload();

        }

        #region ICommand

        public override void Run_ResetCommand() {
            if (_spvm != null)
                SetInitSearchPanel();
            SettleTranLst = new ObservableCollection<GetSettleTranResult>();
            //LoadData();
            //Before_SearchCommand();
            //Run_SearchCommand();
            base.Run_ResetCommand();
        }

        private void OnCheckAllCommand() {
            if (SettleTranLst != null) {
                foreach (var result in SettleTranLst)
                    result.wIsChecked = true;
                RaisePropertyChanged("SettleTranLst");
            }
        }

        private void OnUncheckAllCommand() {
            if (SettleTranLst != null) {
                foreach (var result in SettleTranLst)
                    result.wIsChecked = false;
                RaisePropertyChanged("SettleTranLst");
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

        public override bool Before_SearchCommand() {
            //必需要有一行記錄作檢查
            //if no agent, need 2次授權
            Set_FunctionEvent("wIsInputAgent", (string.IsNullOrEmpty(SearchPanelVM.UcAgentCodeVM.wAgentCodeIn) ? "N" : "Y"), typeof(string));

            SearchStr = _spvm.GetSearchStr();
            __PageAgentCodeIn = _spvm.UcAgentCodeVM.wAgentCodeIn;

            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            SearchStr_Org = _spvm.GetSearchStr();
            //Run_Base_Command(CommandLst.SearchCommand);
            //Check_ActionCodeProcess(ActionType.SEARCH.ToString(), new ModelBase(), this.FunctionCd);
            LoadData();
            base.Run_SearchCommand();

        }


        #endregion


        public void SaveRecord(string wAgentCodeIn, string wYearMth) {
            try {
                SetSettleTranAdminModeRt rt = new SetSettleTranAdminModeRt();
                SetSettleTranAdminModeRp _u = new SetSettleTranAdminModeRp();

                List<SetSettleTranAdminModeResult> list = new List<SetSettleTranAdminModeResult>();
                list.Add(new SetSettleTranAdminModeResult { wAgentCodeIn = wAgentCodeIn, wYearMth = wYearMth, wUpdBy = UpdateUserRid, wAuthBy = UpdateAuthRid, wCompNo = LoginInfo.wCompNo, wInputShift = LoginInfo.wInputShift });
                rt.bActionType = 'U';
                rt.pData = list.ToArray();
                _u = _repository.SetSettleTranAdminMode(rt);
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, ex.Message);
            }
            //MessageBox.Show("1232412423");
        }

        public override bool Before_SaveCommand() {
            if (SettleTranLst == null) {
                ShowMessage(DialogType.Caution, string.Concat(Lang.txtPlease, Lang.global_txtSearchAgent));
                return false;
            } else if (SettleTranLst.Where(v => v.wIsChecked).Count().Equals(0)) {
                ShowMessage(DialogType.Caution, string.Concat(Lang.statusPlsSelect, Lang.txtPay, Lang.wAgentCode));
                return false;
            }

            return true;
        }

        public override void Run_SaveCommand() {
            try {
                ObservableCollection<GetSettleTranResult> _checkedList = new ObservableCollection<GetSettleTranResult>();
                _checkedList = new ObservableCollection<GetSettleTranResult>(SettleTranLst.Where(v => !v.wIsChecked).ToList());
                foreach (GetSettleTranResult result in SettleTranLst.Where(v => v.wIsChecked))
                    SaveRecord(result.wAgentCodeIn, result.wYearMth);
                SettleTranLst = _checkedList;
                base.Run_SaveCommand();
                ShowMessage(DialogType.Information, Lang.global_msgSuccess);
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgFail + " " + _ex.Message);
            }
        }


        #region SearchPanel
        private void SetInitSearchPanel() {
            _spvm.Reset();
            _spvm.wText1 = LoginInfo.wInputDate.Value.ToString(ConstantString.STR_DATE_YEARMTH);
        }
        //Search Panel Binding
        private SearchPanelViewModel _spvm;
        /// <summary>
        /// 過濾器： 週期,戶口,中文姓名
        /// </summary>
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (_spvm == null) {
                    _spvm = new SearchPanelViewModel(this.FunctionCd);

                    _spvm.SearchPanelModel = new List<Base.Model.SearchPanelModel>();

                    //週期
                    _spvm.SearchPanelModel.Add(new SearchPanelModel() {
                        pControl = SearchControl.Text1,
                        pVisibility = true,
                        pSeq = 1,
                        pText_Text = Lang.global_txtYearMth,
                        pText_Type = TextType.YEARMTH,
                        pText_MaxLength = 6,
                        pParentPanel = ParentPanel.NormalPanel
                    });

                    //戶口
                    _spvm.SearchPanelModel.Add(new SearchPanelModel() {
                        pControl = SearchControl.AgentCode,
                        pVisibility = true,
                        pSeq = 2,
                        pAgentCode_Text = Lang.global_txtAgent,
                        pParentPanel = ParentPanel.NormalPanel
                    });

                    //中文姓名
                    _spvm.SearchPanelModel.Add(new SearchPanelModel() {
                        pControl = SearchControl.Text2,
                        pVisibility = true,
                        pSeq = 3,
                        pText_Text = Lang.global_txtCName,
                        pParentPanel = ParentPanel.NormalPanel
                    });

                    _spvm.PropertyChanged += _spvm_PropertyChanged;
                    //SetInitSearchPanel();
                }
                return _spvm;
            }
        }

        private void _spvm_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "wText1":
                    break;
                case "wText2":
                    break;
            }
        }

        #endregion

        private ObservableCollection<GetSettleTranResult> _SettleTranLst;
        public ObservableCollection<GetSettleTranResult> SettleTranLst {
            get { return _SettleTranLst; }
            set {
                Set(() => SettleTranLst, ref _SettleTranLst, value);
                RaisePropertyChanged("SettleTranLst");
            }
        }
        private UcPagerViewModel _UcPagerVM;
        public UcPagerViewModel UcPagerVM {
            get {
                if (_UcPagerVM == null) {
                    _UcPagerVM = new UcPagerViewModel();
                    _UcPagerVM.PropertyChanged += _UcPagerVM_PropertyChanged;
                }
                return _UcPagerVM;
            }
        }
        private void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                case "SortParam":
                    if (SearchStr_Org != _spvm.GetSearchStr()) {
                        Run_Base_Command(CommandLst.SearchCommand);
                    } else {
                        LoadData();
                    }
                    break;
            }
        }

        private async void LoadData() {
            try {

                IsBusy = true;
                int Period;
                if (_spvm.wText1 != null && _spvm.wText1.Length == 6 && int.TryParse(_spvm.wText1, out Period)) { // wText1 週期
                    if (Period < 201512) {
                        //普通出糧
                        SettleTranLst = new ObservableCollection<GetSettleTranResult>();
                        var _rt1 = new GetSettleTranDtlSumRt() {
                            pYearMth = SearchPanelVM.wText1,
                            pSettleTranNo = "",
                            pAgentCodeIn = "",
                            pLocationGrp = "",
                            pLineGrp = LoginInfo.wLineGrp,
                            pTryRun = SearchPanelVM.wCheckBox1,
                            pType = "H_Paid",
                            bPageNum = _UcPagerVM.PageNum,
                            bPageSize = _UcPagerVM.PageSize,
                            bSort = _UcPagerVM.SortParam
                        };
                        var _rtn1 = await _repository.GetSettleTranDtlSum(_rt1);
                        if (_rtn1.msg == "OK") {

                            var _rt = new GetSettleTranRt() {
                                pYearMth = SearchPanelVM.wText1,
                                pAgentCodeIn = SearchPanelVM.UcAgentCodeVM.wAgentCodeIn,
                                pAgentCName = SearchPanelVM.wText2,
                                pUserLineGrp = LoginInfo.wLineGrp,
                                pLocationGrp = "mac01",
                                pStatus = "",
                                pShowType = ""
                            };
                            var _rtn = await _repository.GetSettleTran(_rt);
                            if (_rtn.msg == "OK" && _rtn.wRecordCount > 0) {


                                ObservableCollection<GetSettleTranResult> list = new ObservableCollection<GetSettleTranResult>(_rtn.wLst.Where(q => q.wStatus.Equals('O')).OrderByDescending(q => q.wCurDateTime));
                                foreach (GetSettleTranResult result in list)
                                    if (result.wStatus.Equals('O'))
                                        SettleTranLst.Add(new GetSettleTranResult {
                                            wAgentCName = result.wAgentCName,
                                            wAgentCode = result.wAgentCode,
                                            wAgentCodeIn = result.wAgentCodeIn,
                                            wAgentEName = result.wAgentEName,
                                            wAgentCode_Display = result.wAgentCode_Display,
                                            wYearMth = result.wYearMth,
                                            wCommissionCutOff10KText = result.wCommissionCutOff10KText,
                                            wIOUAmt = result.wCommissionCutoff,
                                            wBFExp = result.wCommissionCutoffHKD,
                                            wPaidByCName = result.wPaidByCName,
                                            wPaidCompCName = result.wPaidCompCName,
                                            wPaidShift = result.wPaidShift,
                                            wPaidDt = result.wPaidDt,
                                            wRecByCName = result.wRecByCName,
                                            wAuthBy = result.wAuthBy,
                                            wIVRAuthBy = result.wIVRAuthBy,
                                            wIVRAuthDt = result.wIVRAuthDt,
                                            wRemark = result.wRemark,
                                            wPaidCompNo = 0

                                        });

                                UcPagerVM.RecordCount = list.FirstOrDefault().wCnt ?? 0;

                            }
                        }
                    } else {
                        ////綜合出糧
                        SettleTranLst = new ObservableCollection<GetSettleTranResult>();
                        var _lstRt = new GetSettleTranComplexRt() {
                            pYearMth = SearchPanelVM.wText1,
                            pUserLineGrp = LoginInfo.wLineGrp,
                            pAgentCodeIn = SearchPanelVM.UcAgentCodeVM.wAgentCodeIn != null ? SearchPanelVM.UcAgentCodeVM.wAgentCodeIn : "",
                            pAgentCName = SearchPanelVM.wText2,
                            pPaidCompNo = 0,
                            pStatus = "",
                            pShowType = "",
                            pIsTryRun = "N",
                            bPageNum = _UcPagerVM.PageNum,
                            bPageSize = _UcPagerVM.PageSize,
                            bSort = _UcPagerVM.SortParam
                        };
                        var _lstRtn = await _repository.GetSettleTranComplexLst(_lstRt);
                        if (_lstRtn.msg == "OK" && _lstRtn.wRecordCount > 0) {
                            foreach (GetSettleTranComplexLstResult result in _lstRtn.wLst) {
                                if (result.wStatus.Equals('O'))
                                    SettleTranLst.Add(new GetSettleTranResult {
                                        //ExtensionData = result.ExtensionData,
                                        wAgentCName = result.wAgentCName,
                                        wAgentCode = result.wAgentCode,
                                        wAgentCodeIn = result.wAgentCodeIn,
                                        wAgentEName = result.wAgentEName,
                                        wAgentCode_Display = result.wAgentCode_Display,
                                        wYearMth = result.wYearMth,
                                        wCommissionCutOff10KText = result.wSalaryStr,
                                        wIOUAmt = result.wIOUAmt,
                                        wBFExp = result.wBFExpAmt,
                                        wPaidByCName = result.wPaidByCName,
                                        wPaidCompCName = result.wPaidCompCName,
                                        wPaidShift = result.wPaidShift,
                                        wPaidDt = result.wPaidDt,
                                        wRecByCName = result.wRecByCName,
                                        wAuthBy = result.wAuthBy,
                                        wIVRAuthBy = result.wIVRAuthBy,
                                        wIVRAuthDt = result.wIVRAuthDt,
                                        wRemark = result.wRemark,
                                        wPaidCompNo = 0
                                    });
                            }

                            UcPagerVM.RecordCount = _lstRtn.wLst.FirstOrDefault().wCnt ?? 0;
                        }
                    }

                    if (SettleTranLst.Count.Equals(0)) {
                        if (SettleTranLst != null)
                            SettleTranLst.Clear();

                        if (_spvm != null)
                            SetInitSearchPanel();

                        UcPagerVM.RecordCount = 0;
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);

                    }
                } else {
                    if (string.IsNullOrEmpty(_spvm.wText1.Trim()))
                        ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.global_txtYearMth));
                    else
                        ShowMessage(DialogType.Caution, Lang.global_YearMthLengthOnlySix);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, "");
            } finally {
                IsBusy = false;
            }
        }



        private string _wSettleCommission;
        public string wSettleCommission {
            get { return _wSettleCommission; }
            set {
                Set(() => wSettleCommission, ref _wSettleCommission, value);
                RaisePropertyChanged("wSettleCommission");
            }
        }


        private bool _isCheckedAll;
        public bool IsCheckedAll {
            get { return this._isCheckedAll; }
            set {
                if (SettleTranLst != null) {
                    Set(() => IsCheckedAll, ref _isCheckedAll, value);
                    this.SettleTranLst.ToList().ForEach(x => x.wIsChecked = value);
                    RaisePropertyChanged("IsSelectedAll");
                    RaisePropertyChanged("SettleTranLst");
                }
            }
        }

    }
}
