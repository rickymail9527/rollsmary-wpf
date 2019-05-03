using GalaSoft.MvvmLight.Command;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Settlement.Model;
using RollsMary.Settlement.Service;
using RollsMary.Settlement.SettlementService;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Windows;
using System.Windows.Input;
namespace RollsMary.Settlement.ViewModel {
    /// <summary>
    /// 月結其他設定記錄
    /// </summary>
    public class SettleItemSetOtherDtlViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<SettleItemSetOtherDtlViewModel>(TypeKey);
        }

        #region private properties
        private SettlementRepository _repository = new SettlementRepository();
        #endregion

        #region getters and setters
        private GetSettleItemSetOther_ByRowIDResult _SettleItemSetOtherResult;
        public GetSettleItemSetOther_ByRowIDResult SettleItemSetOtherResult {
            get { return _SettleItemSetOtherResult; }
            set { Set(() => SettleItemSetOtherResult, ref _SettleItemSetOtherResult, value); }
        }
        //private UcAgentViewModel __ucAgentCdVM;
        //public UcAgentViewModel UcAgentCdVM {
        //    get { return __ucAgentCdVM; }
        //    set { Set(() => UcAgentCdVM, ref __ucAgentCdVM, value); }
        //}

        private UcAgentViewModel __ucAgentCdVM;
        public UcAgentViewModel UcAgentCdVM {
            get {
                //Load when using control
                if (__ucAgentCdVM == null) {
                    __ucAgentCdVM = new RollsMary.Base.ViewModel.UserControls.UcAgentViewModel(this.FunctionCd);
                    __ucAgentCdVM.wAgentCodeText = Lang.global_txtAgent;
                }
                return __ucAgentCdVM;
            }
        }
        private string _TxtSetCodeDesc;
        public string TxtSetCodeDesc {
            get { return _TxtSetCodeDesc; }
            set { Set(() => TxtSetCodeDesc, ref _TxtSetCodeDesc, value); }
        }
        private string _wValue = "0";
        public string wValue {
            get { return _wValue; }
            set { Set(() => wValue, ref _wValue, value); }
        }
        private Visibility _IsLstBoxVisible = Visibility.Collapsed;
        public Visibility IsLstBoxVisible {
            get { return _IsLstBoxVisible; }
            set {
                Set(() => IsLstBoxVisible, ref _IsLstBoxVisible, value);
                RaisePropertyChanged("IsTxtBoxVisible");
            }
        }
        public Visibility IsTxtBoxVisible {
            get {
                if (IsLstBoxVisible == Visibility.Visible) {
                    return Visibility.Collapsed;
                } else {
                    return Visibility.Visible;
                }
            }
        }
        #endregion

        #region ICommand
        //Combobox Command
        private ICommand _SelectionChangedCommand;
        public ICommand SelectionChangedCommand {
            get {
                if (_SelectionChangedCommand == null) {
                    _SelectionChangedCommand = new RelayCommand<object>((param) => SelectionChangedData(param));
                }
                return _SelectionChangedCommand;
            }
        }
        #endregion

        #region public function
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.SETTLEITEMSETOTHERDTL;
            //@@ModuleTitle = Lang.typeSETTLEITEMSETOTHERLST_Core;
            SetDtlTitleName(Lang.typeSETTLEITEMSETOTHERLST_Core);
            base.Set_ViewModel();
        }

        public override void Preload() {
            LoadData();
            base.Preload();
        }

        //Command Function
        public override bool Before_SaveCommand() {
            if (string.IsNullOrEmpty(UcAgentCdVM.wAgentCode) || string.IsNullOrEmpty(SettleItemSetOtherResult.wYearMth) || string.IsNullOrEmpty(SettleItemSetOtherResult.wSetCode)) {//週期長度只能為6
                ShowMessage(DialogType.Caution, Lang.global_msgMissData);
                return false;
            } else if (SettleItemSetOtherResult.wYearMth.Length != 6) {
                ShowMessage(DialogType.Information, Lang.global_YearMthLengthOnlySix);
                return false;
            } else if (IsLstBoxVisible == Visibility.Visible) {
                SettleItemSetOtherResult.wValue = Convert.ToInt32(wValue);
            }
            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            SaveData();
            base.Run_SaveCommand();
        }

        public override void Run_DelCommand() {
            //if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel) == MessageBoxResult.OK) {
            SaveData('D');
            //}
            base.Run_DelCommand();
        }
        #endregion

        #region private function
        private async void LoadData() {
            GetSettleItemSetOther_ByRowIDRp _c = await _repository.GetSettleItemSetOther_ByRowID((ParamIn == null) ? -1 : ((EditSettleItemMessage)ParamIn).RowId);
            SettleItemSetOtherResult = _c.wLst;
            if (SettleItemSetOtherResult != null) {
                UcAgentCdVM.wAgentCodeIn = SettleItemSetOtherResult.wAgentCodeIn;
                UcAgentCdVM.wAgentCode = SettleItemSetOtherResult.wAgentCode;
            } else {
                SettleItemSetOtherResult = new GetSettleItemSetOther_ByRowIDResult() {
                    wCompNo = LoginInfo.wCompNo,
                    wCageCodeIn = LoginInfo.wCageCodeIn,
                    wAgentCodeIn = UcAgentCdVM.wAgentCodeIn,
                    wYearMth = "",
                    wSetCode = "",
                    wValue = 0,
                    wRemark = "",
                    wUpdBy = 0,
                    wCurrCode = LoginInfo.wCurrCode,
                    wUpdDt = DateTime.UtcNow.AddHours(8)
                };
                Set_CommandEnable(CommandLst.DelCommand, false);
            }
        }
        private async void SaveData(char? bActionType = null) {
            SettleItemSetOtherResult.wAgentCodeIn = UcAgentCdVM.wAgentCodeIn;
            SettleItemSetOtherResult.wAgentCode = UcAgentCdVM.wAgentCode;
            SettleItemSetOtherResult.wUpdBy = base.UpdateUserRid ?? 0;
            SettleItemSetOtherResult.wUpdDt = DateTime.UtcNow.AddHours(8);
            string _rtn = await _repository.SetSettleItemSetOther(new List<GetSettleItemSetOther_ByRowIDResult>() { SettleItemSetOtherResult }, bActionType == null ? ((EditSettleItemMessage)ParamIn).pActionType : bActionType.Value);
            if (_rtn == "OK") {
                ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                base.Run_CloseCommand();
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rtn);
            }
        }
        private void SelectionChangedData(object pData) {
            //foreach (Share.Models.mLookup item in Share.Global.SysInfo.mLookup.Where(q => q.wType.IndexOf("SETTLE_OTHERSET") == 0 && q.wLang == SysInfo.LANGUAGE).OrderBy(o => o.wSeqNo)) {
            //    _lst.Add(new Models.Option() { Key = item.wCode, Title = item.wTitle,item.wdescr });
            //}
            if (pData is Share.Models.Option) {
                TxtSetCodeDesc = (pData as Share.Models.Option).wDescr;
                if ((pData as Share.Models.Option).Key == "DK_NoDeCardExp") {
                    IsLstBoxVisible = Visibility.Visible;
                    if (SettleItemSetOtherResult.wValue == 0) {
                        wValue = "0";
                    } else if (SettleItemSetOtherResult.wValue == 1) {
                        wValue = "1";
                    }
                } else {
                    IsLstBoxVisible = Visibility.Collapsed;
                }
            }
        }
        #endregion
    }
}
