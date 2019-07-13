using GalaSoft.MvvmLight.Command;
using RollsMary.Base.BaseService;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Windows;
using System.Windows.Input;

namespace RollsMary.Base.ViewModel.UserControls {
    public class UcMthEndFxRateViewModel : ViewModelBase {

        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            //AgentList.Clear();
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcMthEndFxRateViewModel>(TypeKey);
        }

        public Service.BaseRepository __repository = new Service.BaseRepository();
        private bool AgentLock = false;

        public UcMthEndFxRateViewModel() {

        }
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.UCAGENTLIST;
            ModuleTitle = "Uc AgentList";
            VisYearMth = Visibility.Visible;
            VisComboCurrency = Visibility.Visible;
            VisSeachBtn = Visibility.Visible;
            ListViewHeight = 1000;
            wCurrCode = "";
            IsEnableEdit = false;
        }

        #region DataBinding
        private DataList<GetMthEndFxRateResult> _MthEndFxRateLst;
        public DataList<GetMthEndFxRateResult> MthEndFxRateLst {
            get { return _MthEndFxRateLst; }
            set { Set(() => MthEndFxRateLst, ref _MthEndFxRateLst, value); }
        }
        #endregion DataBinding

        //private ICommand __ItemRemoveCommand;
        //public ICommand ItemRemoveCommand {
        //    get {
        //        if (__ItemRemoveCommand == null) {
        //            __ItemRemoveCommand = new RelayCommand<GetAgentByAgentCodeResult>((value) => RemoveItem(value));
        //        }
        //        return __ItemRemoveCommand;
        //    }
        //}

        private ICommand __SaveCommand;
        public ICommand SaveCommand {
            get {
                if (__SaveCommand == null) {
                    __SaveCommand = new RelayCommand(SaveMthEndFxRate);
                }
                return __SaveCommand;
            }
        }

        private ICommand __SearchCommand;
        public ICommand SearchCommand {
            get {
                if (__SearchCommand == null) {
                    __SearchCommand = new RelayCommand(LoadMthEndFxRate);
                }
                return __SearchCommand;
            }
        }

        private Visibility __VisYearMth;
        public Visibility VisYearMth {
            get { return __VisYearMth; }
            set { Set(() => VisYearMth, ref __VisYearMth, value); }
        }
        private Visibility __VisComboCurrency;
        public Visibility VisComboCurrency {
            get { return __VisComboCurrency; }
            set { Set(() => VisComboCurrency, ref __VisComboCurrency, value); }
        }

        private Visibility __VisSeachBtn;
        public Visibility VisSeachBtn {
            get { return __VisSeachBtn; }
            set { Set(() => VisSeachBtn, ref __VisSeachBtn, value); }
        }

        private bool __IsEnableEdit = true;
        public bool IsEnableEdit { get { return __IsEnableEdit; } set { Set(() => IsEnableEdit, ref __IsEnableEdit, value); } }

        private int __ListViewHeight;
        public int ListViewHeight {
            get { return __ListViewHeight; }
            set { Set(() => ListViewHeight, ref __ListViewHeight, value); }
        }

        private string _wYear = DateTime.UtcNow.AddHours(8).Year.ToString();
        public string wYear {
            get { return _wYear; }
            set {
                Set(() => wYear, ref _wYear, value);
                wSettlePeriod = wYear + wMonth;
            }
        }

        private string _wMonth = DateTime.UtcNow.AddHours(8).Month.ToString().PadLeft(2, '0');
        public string wMonth {
            get { return _wMonth; }
            set {
                Set(() => wMonth, ref _wMonth, value);
                wSettlePeriod = wYear + wMonth;
            }
        }

        private bool _hasAllYearMthLst = false;
        public bool HasAllYearMthLst {
            get { return _hasAllYearMthLst; }
            set {
                Set(() => HasAllYearMthLst, ref _hasAllYearMthLst, value);
                if (HasAllYearMthLst) {
                    wMonth = String.Empty;
                    wYear = String.Empty;
                }
            }
        }

        private string _wYearMthText = Lang.wYearMth;
        public string wYearMthText { get { return _wYearMthText; } set { Set(() => wYearMthText, ref _wYearMthText, value); } }

        public List<Option> YearLstResult {
            get {
                return HasAllYearMthLst ? YearLst.OptionsAll : YearLst.Options;
            }
        }

        public List<Option> MonthLstResult {
            get {
                return HasAllYearMthLst ? MonthLst.OptionsAll : MonthLst.Options;
            }
        }

        private string __wSettlePeriod;
        public string wSettlePeriod {
            get { return __wSettlePeriod; }
            set {
                Set(() => wSettlePeriod, ref __wSettlePeriod, value);
            }
        }

        private string __loationGrp;
        public string LoationGrp {
            get { return __loationGrp; }
            set {
                Set(() => LoationGrp, ref __loationGrp, value);
            }
        }

        private string __wType;
        public string wType {
            get { return __wType; }
            set {
                Set(() => wType, ref __wType, value);
            }
        }

        public void SearchCmd() {
            LoadMthEndFxRate();
        }

        private string __wCurrCode;
        public string wCurrCode {
            get { return __wCurrCode; }
            set {
                Set(() => wCurrCode, ref __wCurrCode, value);
            }
        }

        private string __HideColumns = "";
        public string HideColumns { get { return __HideColumns; } set { Set(() => HideColumns, ref __HideColumns, value); } }

        #region private functions
        private async void LoadMthEndFxRate() {
            if (MthEndFxRateLst != null) {
                MthEndFxRateLst.Clear();
            }
            try {
                IsBusy = true;
                LoationGrp = "";
                char _GenRec = 'N';

                GetMthEndFxRateRt _rt = new GetMthEndFxRateRt() { pLocationGrp = LoationGrp, pSettlePeriod = wYear + wMonth, pAgentCodeIn = "", pGenRec = _GenRec, pType = wType, pCurrCode = wCurrCode };
                GetMthEndFxRateRp _u = await __repository.GetMthEndFxRate(_rt);
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        MthEndFxRateLst = new DataList<GetMthEndFxRateResult>(_u.wLst);

                        foreach (GetMthEndFxRateResult item in MthEndFxRateLst) {
                            item.wIsEnableEdit = IsEnableEdit;
                        }
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }
            } finally {
                IsBusy = false;
            }
        }

        public void SaveMthEndFxRate() {
            if (MthEndFxRateLst != null) {
                if (MthEndFxRateLst.Count > 0) {
                    GetMthEndFxRateResult _data = MthEndFxRateLst.FirstOrDefault();
                    char _ActionType = (_data.RowID == 0) ? 'I' : 'U';

                    //DataList<GetMthEndFxRateResult> UpdateData = MthEndFxRateLst.GetChange();
                    //foreach (var item in UpdateData) {
                    //    item.wUpdBy = UpdateUserRid ?? 0;
                    //    item.wType = wType;
                    //}

                    foreach (GetMthEndFxRateResult item in MthEndFxRateLst) {
                        item.wUpdBy = UpdateUserRid ?? 0;
                        item.wType = wType;
                        item.RecordState = (_data.RowID == 0) ? "I" : "U";
                    }
                    SetMthEndFxRateRt _pRt = new SetMthEndFxRateRt() {
                        bMainCompNo = LoginInfo.wCompMainNo,
                        bActionType = _ActionType,
                        pData = MthEndFxRateLst.ToArray(),
                        pLocationGrp = LoationGrp,
                        pSettlePeriod = wYear + wMonth,
                        pType = wType
                    };

                    SetMthEndFxRateRp _u = __repository.SetMthEndFxRate(_pRt);
                    if (_u.msg == "" || _u.msg == "OK") {
                        ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                    } else
                        ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _u.msg);
                }
            }
        }

        //private void RemoveItem(GetAgentByAgentCodeResult pRecord) {
        //    if (pRecord != null) {
        //        AgentList.Remove(pRecord);
        //    }
        //}
        #endregion

    }
}
