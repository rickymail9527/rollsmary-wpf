using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Core.CoreService;
using RollsMary.Core.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Linq;
using System.Windows.Input;

namespace RollsMary.Core.ViewModel.UserControls {

    public class SearchMarkerViewModel : ViewModelBase {

        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<SearchMarkerViewModel>(TypeKey);
        }

        #region properties

        private ICoreRepository __repository;

        #endregion properties

        #region constructor

        public SearchMarkerViewModel() {
            __repository = new CoreRepository();
            SearchCommand = new RelayCommand(OnSearchCommand);
        }

        #endregion constructor

        #region getter and setter

        private string _wSearchLabel = Lang.txtSearchMarker;
        public string wSearchLabel { get { return _wSearchLabel; } set { Set(() => wSearchLabel, ref _wSearchLabel, value); } }

        private string _wSearchText;
        public string wSearchText { get { return _wSearchText; } set { Set(() => wSearchText, ref _wSearchText, value); } }

        private bool _IsSearchEnable = true;
        public bool IsSearchEnable { get { return _IsSearchEnable; } set { Set(() => IsSearchEnable, ref _IsSearchEnable, value); } }

        #endregion getter and setter

        #region ICommand

        public ICommand SearchCommand { get; set; }

        #endregion ICommand

        #region private functions

        private async void OnSearchCommand() {
            IsSearchEnable = false;
            try {
                if (!String.IsNullOrEmpty(wSearchText)) {
                    GetIOURefNoRt _rt = new GetIOURefNoRt() { pRefNo = wSearchText, bUserLineGrp = LoginInfo.wLineGrp };
                    GetIOURefNoRp _u = await __repository.GetIOURefNo(_rt);
                    if (_u.msg == "OK") {
                        if (_u.wRecordCount == 0) {
                            ShowMessage(DialogType.Information, Lang.txtErrSearchMarker);
                        } else {
                            GetIOURefNoResult _data = _u.wLst.FirstOrDefault();
                            if (_u.wRecordCount == 1) {

                                bool _EnableMarkerV2 = SysInfo.GetLoginInfoSysParam("IS_ENABLE_MARKERV2", "") == "Y";

                                if (_u.wType == "IOU") {

                                    if (_EnableMarkerV2) {
                                        if (Check_RoleFunction("VIEW", _data.wType == "CH" ? "MARKERDTLV2_CH" : LoginInfo.wIsDICJ ? "MARKERDTLV2_DICJ" : "MARKERDTLV2")) {
                                            CreatePage("RollsMary.Marker.dll",
                                        LoginInfo.wIsDICJ ? "RollsMary.Marker.View.MarkerDtlV2_DICJView" : "RollsMary.Marker.View.MarkerDtlV2View",
                                        _data.wType == "CH" ? "MARKERDTLV2_CH" : "MARKERDTLV2",
                                        new ModelBase() { bRowID = _data.RowID ?? 0, bFunctionCd = _data.wType == "CH" ? "MARKERDTLV2_CH" : "MARKERDTLV2" },
                                        ActionType.EDIT);
                                        } else {
                                            ShowMessage(DialogType.Information, Lang.global_msgUNAUTHORIZED);
                                        }
                                    } else {
                                        if (Check_RoleFunction("VIEW", _data.wType == "CH" ? "MARKERDTL_C" : "MARKERDTL")) {
                                            CreatePage("RollsMary.Marker.dll",
                                        "RollsMary.Marker.View.MarkerDtlView",
                                        _data.wType == "CH" ? "MARKERDTL_C" : "MARKERDTL",
                                        new ModelBase() { bRowID = _data.RowID ?? 0, bFunctionCd = _data.wType == "CH" ? "MARKERDTL_C" : "MARKERDTL" },
                                        ActionType.NONE);
                                        } else {
                                            ShowMessage(DialogType.Information, Lang.global_msgUNAUTHORIZED);
                                        }
                                    }

                                } else {

                                    if (_EnableMarkerV2) {
                                        if (Check_RoleFunction("VIEW", _data.wType == "F" ? "MARKERDTLV2_F" : "MARKERDTLV2_Y")) {
                                            CreatePage("RollsMary.Marker.dll",
                                        LoginInfo.wIsDICJ ? "RollsMary.Marker.View.MarkerDtlV2_DICJView" : "RollsMary.Marker.View.MarkerDtlV2View",
                                        _data.wType == "F" ? "MARKERDTLV2_F" : "MARKERDTLV2_Y",
                                        new ModelBase() { bRowID = _data.RowID ?? 0, bFunctionCd = _data.wType == "F" ? "MARKERDTLV2_F" : "MARKERDTLV2_Y" },
                                        ActionType.EDIT);
                                        } else {
                                            ShowMessage(DialogType.Information, Lang.global_msgUNAUTHORIZED);
                                        }
                                    } else {
                                        if (Check_RoleFunction("VIEW", _data.wType == "F" ? "SPECIALMARKERDTL_F" : "SPECIALMARKERDTL_Y")) {
                                            CreatePage("RollsMary.Marker.dll",
                                        "RollsMary.Marker.View.SpecialMarkerDtlView",
                                        _data.wType == "F" ? "SPECIALMARKERDTL_F" : "SPECIALMARKERDTL_Y",
                                        new ModelBase() { bRowID = _data.RowID ?? 0, bFunctionCd = _data.wType == "F" ? "SPECIALMARKERDTL_F" : "SPECIALMARKERDTL_Y" },
                                        ActionType.EDIT);
                                        } else {
                                            ShowMessage(DialogType.Information, Lang.global_msgUNAUTHORIZED);
                                        }

                                    }

                                }
                            } else {
                                if (_u.wType == "IOU") {
                                    if (Check_RoleFunction("SEARCH", _data.wType == "CH" ? "MARKERLST_C" : "MARKERLST")) {
                                        CreatePage("RollsMary.Marker.dll",
                                              "RollsMary.Marker.View.MarkerLstView",
                                              _data.wType == "CH" ? "MARKERLST_C" : "MARKERLST",
                                              new BottomSearchMessage() { bRefNo = wSearchText, bFunctionCd = _data.wType == "CH" ? "MARKERLST_C" : "MARKERLST", pAgentCName = wSearchText, pAgentCode = wSearchText, pAgentEName = wSearchText, pType = _data.wType },
                                              ActionType.NONE);
                                    } else {
                                        ShowMessage(DialogType.Information, Lang.global_msgUNAUTHORIZED);
                                    }
                                } else {
                                    if (Check_RoleFunction("SEARCH", _data.wType == "F" ? "SPECIALMARKERDTL_F" : "SPECIALMARKERDTL_Y")) {
                                        CreatePage("RollsMary.Marker.dll",
                                             "RollsMary.Marker.View.SpecialMarkerLstView",
                                              _data.wType == "F" ? "SPECIALMARKERDTL_F" : "SPECIALMARKERDTL_Y",
                                              new BottomSearchMessage() { bFunctionCd = _data.wType == "F" ? "SPECIALMARKERDTL_F" : "SPECIALMARKERDTL_Y", bRefNo = wSearchText, pAgentCName = wSearchText, pAgentCode = wSearchText, pAgentEName = wSearchText, pType = _data.wType },
                                             ActionType.EDIT);
                                    } else {
                                        ShowMessage(DialogType.Information, Lang.global_msgUNAUTHORIZED);
                                    }
                                }
                            }
                        }
                    } else {
                        ShowMessage(DialogType.Information, Lang.global_msgError + "\n" + _u.msg);
                    }
                }
            } finally {
                IsSearchEnable = true;
            }
        }

        #endregion private functions
    }
}