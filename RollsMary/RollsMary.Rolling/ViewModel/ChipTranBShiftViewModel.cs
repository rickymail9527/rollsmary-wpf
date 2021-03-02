using GalaSoft.MvvmLight.Command;
using RollsMary.Base.ViewModel;
using RollsMary.Rolling.Model.Messages;
using RollsMary.Rolling.RollingService;
using RollsMary.Rolling.Service;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows;
using System.Windows.Controls;

namespace RollsMary.Rolling.ViewModel {
    public class ChipTranBShiftViewModel : ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<ChipTranBShiftViewModel>(TypeKey);
        }

        #region private properties
        private string _type = string.Empty;
        private RollingRepository _repository = new RollingRepository();
        #endregion private properties
        public ChipTranBShiftViewModel() {

        }

        #region getters and setters
        private string _TotalAmt;
        public string TotalAmt { get { return _TotalAmt; } set { Set(() => TotalAmt, ref _TotalAmt, value); } }

        private Visibility _VisChipTran;
        public Visibility VisChipTran { get { return _VisChipTran; } set { Set(() => VisChipTran, ref _VisChipTran, value); } }

        private Visibility _VisChipTranV2;
        public Visibility VisChipTranV2 { get { return _VisChipTranV2; } set { Set(() => VisChipTranV2, ref _VisChipTranV2, value); } }

        private ObservableCollection<GetCounterChipTranResult> _ChipTranLst;
        public ObservableCollection<GetCounterChipTranResult> ChipTranLst { get { return _ChipTranLst; } set { Set(() => ChipTranLst, ref _ChipTranLst, value); } }

        private ObservableCollection<GetCounterChipTranV2Result> _ChipTranV2Lst;
        public ObservableCollection<GetCounterChipTranV2Result> ChipTranV2Lst { get { return _ChipTranV2Lst; } set { Set(() => ChipTranV2Lst, ref _ChipTranV2Lst, value); } }
        #endregion getters and setters

        #region Commands
        private RelayCommand<object> _ExportCommand;
        public RelayCommand<object> ExportCommand {
            get {
                if (_ExportCommand == null) {
                    _ExportCommand = new RelayCommand<object>((value) => OnExportCommand(value));
                }
                return _ExportCommand;
            }
        }
        #endregion Commands

        #region public functions
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.CHIPTRANBSHIFT;
            //@@ModuleTitle = Lang.txtChipTranBShift;
            TitleName = Lang.txtChipTranBShift;
            base.Set_ViewModel();
        }
        public override void Preload() {
            VisChipTran = VisChipTranV2 = Visibility.Collapsed;
            TotalAmt = "0";
            LoadData();
            base.Preload();
        }

        //public override void Run_ListViewExportCommand(object pListView) {
        //    string _tag = Func.GetListViewTag(pListView);
        //    switch (_tag) {
        //        case "GetCounterChipTranResult":
        //            base.Base_ListViewExport<GetCounterChipTranResult>(pListView);
        //            break;
        //        case "GetCounterChipTranV2Result":
        //            base.Base_ListViewExport<GetCounterChipTranV2Result>(pListView);
        //            break;
        //    }
        //}

        #endregion public functions

        #region private functions
        private void LoadData() {
            IsBusy = true;
            try {
                ViewChipTranMessage param = (ParamIn is ViewChipTranMessage) ? (ViewChipTranMessage)ParamIn : (ViewChipTranMessage)ParamIn.bData;
                if (!param.pIsV2) {
                    LoadGetCounterChipTran(param.pCounterChipTran);
                    _type = "ChipTran";
                } else {
                    LoadGetCounterChipTranV2(param.pCounterChipTranV2);
                    _type = "ChipTranV2";
                }
            } finally {
                IsBusy = false;
            }
        }
        private void LoadGetCounterChipTran(List<GetCounterChipTranResult> _rp) {

            if (_rp.Count > 0) {
                ChipTranLst = new ObservableCollection<GetCounterChipTranResult>(_rp);
                TotalAmt = (ChipTranLst.Sum(s => s.wCashChip ?? 0) / Utils.AmtBase()).ToString(ConstantString.STR_AMT_FORMAT);
            } else {
                TotalAmt = String.Empty;
                if (ChipTranLst != null) {
                    ChipTranLst.Clear();
                }
                ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
            }
            VisChipTran = Visibility.Visible;
        }
        private void LoadGetCounterChipTranV2(List<GetCounterChipTranV2Result> _rp) {
            if (_rp.Count > 0) {
                ChipTranV2Lst = new ObservableCollection<GetCounterChipTranV2Result>(_rp);
                decimal _type_CS_Sum = ChipTranV2Lst.Where(w => w.wTranType == "CS").Sum(s => s.wCashChip ?? 0);
                decimal _type_CR_Sum = ChipTranV2Lst.Where(w => w.wTranType == "CR").Sum(s => s.wCashChip ?? 0);
                TotalAmt = ((_type_CS_Sum - _type_CR_Sum) / 10000).ToString(ConstantString.STR_AMT_FORMAT);
            } else {
                TotalAmt = string.Empty;
                if (ChipTranV2Lst != null) {
                    ChipTranV2Lst.Clear();
                }
                ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
            }
            VisChipTranV2 = Visibility.Visible;
        }
        private void OnExportCommand(object pListView) {
            IsBusy = true;
            try {
                if (pListView is ListView) {
                    if (_type == "ChipTran") {
                        if (ChipTranLst.Count > 0) {
                            Share.Helper.Report.ExportToExcel.ExportFromListView<GetCounterChipTranResult>(pListView as ListView);
                        } else {
                            ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                        }
                    } else {
                        if (ChipTranV2Lst.Count > 0) {
                            Share.Helper.Report.ExportToExcel.ExportFromListView<GetCounterChipTranV2Result>(pListView as ListView);
                        } else {
                            ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                        }
                    }
                }
            } finally {
                IsBusy = false;
            }
        }
        #endregion private functions
    }
}
