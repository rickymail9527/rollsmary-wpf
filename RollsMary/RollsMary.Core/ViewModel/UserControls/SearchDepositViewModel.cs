using GalaSoft.MvvmLight.Command;
using RollsMary.Base.ViewModel;
using RollsMary.Core.CoreService;
using RollsMary.Core.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Linq;
using System.Windows.Input;

namespace RollsMary.Core.ViewModel.UserControls {

    public class SearchDepositViewModel : ViewModelBase {

        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<SearchDepositViewModel>(TypeKey);
        }

        #region properties

        private ICoreRepository __repository;

        #endregion properties

        #region constructor

        public SearchDepositViewModel() {
            __repository = new CoreRepository();
            SearchCommand = new RelayCommand(OnSearchCommand);
        }

        #endregion constructor

        #region getter and setter

        private string _wSearchLabel = Lang.txtSearchDeposit;
        public string wSearchLabel { get { return _wSearchLabel; } set { Set(() => wSearchLabel, ref _wSearchLabel, value); } }

        private string _wSearchText;
        public string wSearchText { get { return _wSearchText; } set { Set(() => wSearchText, ref _wSearchText, value); } }

        private bool _IsSearchEnable = true;
        public bool IsSearchEnable { get { return _IsSearchEnable; } set { Set(() => IsSearchEnable, ref _IsSearchEnable, value); } }

        #endregion getter and setter

        #region iCommand

        public ICommand SearchCommand { get; set; }

        #endregion iCommand

        #region private functions

        private async void OnSearchCommand() {
            IsSearchEnable = false;
            try {
                if (!string.IsNullOrEmpty(wSearchText)) {
                    if (wSearchText.StartsWith("MI") || wSearchText.StartsWith("HI")) {
                        GetDepositByRefNoRt _rt = new GetDepositByRefNoRt() { pUserLineGrp = LoginInfo.wLineGrp, pRefNo = wSearchText, pType = 'A' };
                        GetDepositByRefNoRp _u = await __repository.GetDepositByRefNo(_rt);
                        if (_u.msg == "OK") {
                            if (_u.wRecordCount == 1) {
                                if (Check_RoleFunction("UPDATE", wSearchText.StartsWith("MI") ? "CAPITALTRAN_M_DTL" : "CAPITALTRAN_H_DTL")) {
                                    string _targetFunctionCd = wSearchText.StartsWith("MI") ? "CAPITALTRAN_M_DTL_WD" : "CAPITALTRAN_H_DTL_WD";
                                    GetDepositByRefNoResult _data = _u.wLst.FirstOrDefault();
                                    CreatePopup("RollsMary.Store.dll",
                                        "RollsMary.Store.View.CapitalTranDtlView",
                                        "",
                                        new ModelBase() { bFunctionCd = _targetFunctionCd, bRowID = _data.RowID ?? 0 },
                                        true,
                                        ActionType.EDIT);
                                } else {
                                    ShowMessage(DialogType.Information, Lang.global_msgUNAUTHORIZED);
                                }
                            } else {
                                ShowMessage(DialogType.Information, Lang.txtErrSearchChipI);
                            }
                        } else {
                            ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                        }
                    } else {
                        GetDepositByRefNoRt _rt = new GetDepositByRefNoRt() { pUserLineGrp = LoginInfo.wLineGrp, pRefNo = wSearchText, pType = 'H' };
                        GetDepositByRefNoRp _u = await __repository.GetDepositByRefNo(_rt);
                        if (_u.msg == "OK") {
                            if (_u.wRecordCount == 1) {
                                if (Check_RoleFunction("UPDATE", "FINANCIAL_CENTRE") || LoginInfo.wIsDICJ) {
                                    GetDepositByRefNoResult _data = _u.wLst.FirstOrDefault();
                                    CreatePage("RollsMary.Store.dll",
                                        "RollsMary.Store.View.ChipTranDtlView",
                                        "FINANCIAL_CENTRE",
                                        new ModelBase() { bFunctionCd = "FINANCIAL_CENTRE", bRefNo = _data.wRefNo, bRowID = _data.RowID ?? 0 },
                                        ActionType.EDIT);
                                } else {
                                    ShowMessage(DialogType.Information, Lang.global_msgUNAUTHORIZED);
                                }
                            } else if (_u.wRecordCount > 1) {
                                if (Check_RoleFunction("SEARCH", "CHIPTRAN_I_LST")) {
                                    CreatePage("RollsMary.Store.dll",
                                "RollsMary.Store.View.ChipTranILstView",
                                "CHIPTRAN_I_LST",
                                new Base.Model.BottomSearchMessage() { bFunctionCd = "CHIPTRAN_I_LST", bRefNo = wSearchText, pAgentCName = wSearchText, pAgentCode = wSearchText, pAgentEName = wSearchText },
                                ActionType.NONE);
                                } else {
                                    ShowMessage(DialogType.Information, Lang.global_msgUNAUTHORIZED);
                                }
                            } else {
                                ShowMessage(DialogType.Information, Lang.txtErrSearchChipI);
                            }
                        } else {
                            ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                        }
                    }
                }
            } finally {
                IsSearchEnable = true;
            }
        }

        #endregion private functions
    }
}