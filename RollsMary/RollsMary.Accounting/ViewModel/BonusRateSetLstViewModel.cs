using GalaSoft.MvvmLight.Command;
using RollsMary.Accounting.AccountingService;
using RollsMary.Accounting.Service;
using RollsMary.Accounting.View;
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
using System.Windows;
using System.Windows.Input;

namespace RollsMary.Accounting.ViewModel {
    public class BonusRateSetLstViewModel : ViewModelBase {
        public override void Cleanup() {
            if (_spvm != null) {
                _spvm.Cleanup();
            }

            if (_UcPagerVM != null) {
                _UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
                _UcPagerVM.Cleanup();
            }

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<BonusRateSetLstViewModel>(TypeKey);
        }

        #region properties
        private IAccountingRepository __repository = new AccountingRepository();
        private string __curType = "BONUS_ORIGINAL_PERCENT";
        #endregion

        #region public function

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.BONUSRATESETLST;
            TitleName = Lang.typeBONUSRATESETLST_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {
            Set_CommandEnable(CommandLst.DelCommand, false);
            _spvm.UcDateVM.wYearMth = LoginInfo.wYearMth;

            Run_Base_Command(CommandLst.SearchCommand);
            base.Preload();
        }

        public override bool Before_SearchCommand() {
            SearchStr = _spvm.GetSearchStr();
            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            UcPagerVM.PageNum = 1;
            if (_spvm.UcDateVM.wYearMth != "" && _spvm.UcDateVM.wYearMth.Length < 6) {
                _spvm.UcDateVM.wYear = "";
                _spvm.UcDateVM.wMonth = "";
            }
            LoadData();
            base.Run_SearchCommand();
        }

        public override void Run_AddCommand() {
            GetAccountingConditionLstResult _result = new GetAccountingConditionLstResult();
            _result.wEffectYearMth = _spvm.UcDateVM.wYearMth;
            _result.wExpiryYearMth = "";

            ModelBase _param = new ModelBase();
            _param.bActionType = ActionType.INSERT;
            _param.bData = _result;
            CreatePageDtl(_param);
            base.Run_AddCommand();
        }
        public override void Run_ResetCommand() {
            _spvm.UcDateVM.wYearMth = LoginInfo.wYearMth;

            Run_Base_Command(CommandLst.SearchCommand);
            base.Run_ResetCommand();
        }

        private void CreatePageDtl(ModelBase pParam) {
            CreatePage(typeof(BonusRateSetDtlView).Module.Name, typeof(BonusRateSetDtlView).FullName, "BONUSRATESETDTL", pParam, pParam.bActionType);
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            ActionType _actionType = (ActionType)Enum.Parse(typeof(ActionType), pActionType);
            ModelBase _param = new ModelBase();

            switch (_actionType) {
                //case ActionType.INSERT:
                //    GetAccountingMiscLstResult _result = new GetAccountingMiscLstResult();
                //    _result.wYearMth = _spvm.UcDateVM.wYearMth;
                //    _param.bData = _result;
                //    _param.bActionType = ActionType.INSERT;
                //    CreatePageDtl(_param);
                //    break;

                case ActionType.EDIT:
                    _param.bActionType = ActionType.EDIT;
                    _param.bData = pParam.bData;
                    CreatePageDtl(_param);
                    break;

                case ActionType.DELETE:
                    DeleteRec(pParam);
                    break;

                default:
                    break;
            }
            base.px_ProcessAction(pFunctionCd, pActionType, pParam);
        }

        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            //LoadData();
            Run_Base_Command(CommandLst.SearchCommand);
        }

        #endregion public function

        #region getter and setter     

        private SearchPanelViewModel _spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (_spvm == null) {
                    _spvm = new SearchPanelViewModel(this.FunctionCd);
                    _spvm.SearchPanelModel = new List<SearchPanelModel>();
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Date, pDate_YearMthText = Lang.wYearMthEffective, pDateIsShowYearMth = true, pDateIsShowDate = false, pSeq = 1, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    _spvm.UcDateVM.HasAllYearMthLst = true;
                }
                return _spvm;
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

        private ObservableCollection<GetAccountingConditionLstResult> _ConditionLst;
        public ObservableCollection<GetAccountingConditionLstResult> ConditionLst {
            get {
                return _ConditionLst;
            }
            set {
                Set(() => ConditionLst, ref _ConditionLst, value);
            }
        }

        #endregion

        #region icommand

        private ICommand _EditCommand;
        public ICommand EditCommand {
            get {
                if (_EditCommand == null) {
                    _EditCommand = new RelayCommand<GetAccountingConditionLstResult>(OnEditData);
                }
                return _EditCommand;
            }
        }


        private ICommand _delGrid;
        public ICommand delGrid {
            get {
                if (_delGrid == null) {
                    _delGrid = new RelayCommand<object>((param) => DelData(param));
                }
                return _delGrid;
            }
        }


        #endregion icommand

        #region private function

        private async void LoadData() {
            IsBusy = true;
            try {
                GetAccountingConditionLstRt _rt = new GetAccountingConditionLstRt {
                    pQueryType = __curType,
                    pEffectYearMth = _spvm.UcDateVM.wYearMth,
                    pExpiryYearMth = "",
                    pStatus = 'A',
                    pPageNum = _UcPagerVM.PageNum,
                    pPageSize = _UcPagerVM.PageSize
                };

                GetAccountingConditionLstRp _u = await __repository.GetAccountingConditionLstAsync(_rt);
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        ConditionLst = new ObservableCollection<GetAccountingConditionLstResult>(_u.wLst);
                        _UcPagerVM.RecordCount = _u.wLst.Select(x => x.wRecordCount).FirstOrDefault() ?? 0;
                    } else {
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                        if (ConditionLst != null) {
                            ConditionLst.Clear();
                        }
                        _UcPagerVM.RecordCount = 0;
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                    if (ConditionLst != null) {
                        ConditionLst.Clear();
                    }
                    _UcPagerVM.RecordCount = 0;
                }

            } finally {
                IsBusy = false;
            }
        }

        private void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                case "SortParam":
                    LoadData();
                    break;
            }
        }


        private void OnEditData(GetAccountingConditionLstResult obj) {
            Check_ActionCodeProcess(ActionType.EDIT.ToString(), new ModelBase { bData = obj });
        }



        private void DelData(object pRecord) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel) == MessageBoxResult.OK) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = pRecord, bActionType = ActionType.DELETE });
            }
        }


        private void DeleteRec(ModelBase pParam) {
            if (pParam is ModelBase) {
                string _yearMth = "";
                /*
                     if (pParam.bData is GetAccountingMiscLstResult) {
                         _yearMth = ((GetAccountingMiscLstResult)pParam.bData).wYearMth;
                         _locationGrp = ((GetAccountingMiscLstResult)pParam.bData).wLocationGrp;
                     } else {
                         _yearMth = ((GetAccountingMiscLstByGrpResult)pParam.bData).wYearMth;
                         _locationGrp = "";
                     }

                     GetAccountingMiscRp _rp = __repository.GetAccountingCondition(new GetAccountingMiscRt() { pYearMth = _yearMth, pLocationGrp = _locationGrp, pStatus = 'A' });
                     string _type = pParam.bType;

                     if (_rp != null && _rp.wLst.Count() > 0) {
                         List<GetAccountingMiscResult> _lst = new List<GetAccountingMiscResult>();
                         foreach (GetAccountingMiscResult _rc in _rp.wLst.Where(q => q.RowID > 0 && ((q.wLocationGrp != "") || (q.wLocationGrp == ""))).ToList()) {
                             _rc.RecordState = "D";
                             _rc.wUpdby = (long)base.UpdateUserRid;
                             _rc.wUpdDt = DateTime.UtcNow.AddHours(8);
                             _lst.Add(_rc);
                         }
                         SetAccountingMiscRt _rt = new SetAccountingMiscRt();
                         _rt.pLst = _lst.ToArray();
                         _rt.bMainCompNo = LoginInfo.wCompMainNo;
                         _rt.bIp = LoginInfo.wCurrentIp;

                         SetAccountingMiscRp _rtn = __repository.SetAccountingMisc(_rt);
                         if (_rtn.msg == "OK") {
                             ShowMessage(DialogType.Information, Lang.global_msgDelSuccess);
                             LoadData();


                         } else {
                             ShowMessage(DialogType.Error, Lang.global_msgDelFail + "\n" + _rtn.msg);
                         }
                     }
                     */
                //LoadData();
            }
        }

        /*private void LoadPeriod() {
            PeriodYearLst = new ObservableCollection<Option>();
            PeriodYearLst.Add(new Option { Title = Lang.txtAll, Key = "" });
            PeriodMthLst = new ObservableCollection<Option>();
            PeriodMthLst.Add(new Option { Title = Lang.txtAll, Key = "" });

            int _startYear = (Convert.ToInt16(LoginInfo.wYearMth.Substring(0, 4))) - 3;
            int _endYear = _startYear + 10;

            // Year
            while (_startYear <= _endYear) {
                PeriodYearLst.Add(new Option { Title = _startYear.ToString(), Key = _startYear.ToString() });
                _startYear++;
            }
            // Month
            string[] _month = { "01", "02", "03", "04", "05", "06", "07", "08", "09", "10", "11", "12" };
            foreach (string _value in _month) {
                PeriodMthLst.Add(new Option { Title = _value, Key = _value });
            }
        }*/
        #endregion
    }
}
