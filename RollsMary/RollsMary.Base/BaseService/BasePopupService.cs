using GalaSoft.MvvmLight.Messaging;
using RollsMary.Base.BaseService;
using RollsMary.Base.Model;
using RollsMary.Base.Model.Messages;
using RollsMary.Base.View.Popup;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper.Converters;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Threading;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Data;
using System.Windows.Threading;

namespace RollsMary.Base.ViewModel {

    public partial class ViewModelBase : GalaSoft.MvvmLight.ViewModelBase, IDisposable {
        public string FlowCd = "";
        public bool IsFlow = false;
        public bool IsPopup = false;
        public ModelBase ParamIn;
        public ModelBase ParamOut;

        private object _parentPopup = null;

        public AuthorizedModel Authorized { get; private set; }

        private AuthorizedModel __authorized = null;

        #region PopUp Function

        public void PopupAuthorized(AuthorizedModel pAuthorized) {
            __authorized = pAuthorized;
        }

        /// <summary>
        /// override and run when this VM using in popup
        /// </summary>
        public virtual void Preload() {
        }

        /// <summary>
        /// override and Call in VM when finish or cancel
        /// </summary>
        /// <param name="pResult">True = Success | False = Fail</param>
        public virtual void PopupClose(bool pResult = false) {
            Set_Close_AgentLock();
            Cleanup();
            System.Windows.Application.Current.Dispatcher.Invoke(DispatcherPriority.Normal,
                    (ThreadStart)delegate () {
                        if (ParentWindow.IsVisible)
                            ParentWindow.DialogResult = pResult;
                    }
            );
        }

        public virtual void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
        }

        public bool CreatePopup(Type pViewType, string pRtnToken, ModelBase pParam, bool IsPopupButton = false, ActionType pActionType = ActionType.NONE, bool IsPopupAutoLocation = true, bool IsPassAuthorized = true, bool IsPopupFullScreen = false, ScrollBarVisibility pScrollBarVisibility = ScrollBarVisibility.Auto) {
            if (pViewType == typeof(RollsMary.Base.View.Popup.PopupIVRView) || pViewType == typeof(RollsMary.Base.View.Popup.PopupIVR_TelBView)) {
                if ((SysInfo.CiscoIn != null && !string.IsNullOrEmpty(SysInfo.CiscoIn.Guid) && SysInfo.CiscoIn.IsWaitingIVR)
                    || (SysInfo.CiscoOut != null && !string.IsNullOrEmpty(SysInfo.CiscoOut.Guid) && SysInfo.CiscoOut.IsWaitingIVR)) {
                    ShowMessage(DialogType.Warning, "IVR in progress");
                    return false;
                }
            }

            bool _rtnResult = true;

            if (pViewType != typeof(View.Popup.PopupActionByView) && pViewType != typeof(View.Popup.PopupUserCardReaderView)) {
                Messenger.Default.Register<Model.PopupReturnMessage>(this, pRtnToken, m => {
                    Messenger.Default.Unregister<Model.PopupReturnMessage>(this, pRtnToken);

                    if (m.pResult == PopupResultType.Success) {
                        _rtnResult = true;
                    } else {
                        _rtnResult = false;
                    }

                    OnChild_Closed(m.pFunctionCd, m.pResult, m.pResultModel);
                });
            }

            Messenger.Default.Send(new Model.FunctionMessage {
                pViewType = pViewType,
                pRtnToken = pRtnToken,
                pParam = pParam,
                pAuthorized = IsPassAuthorized ? Authorized : null,
                pParentTypeKey = TypeKey,
                pCallMethod = CallMethod.Popup,
                IsPopupButton = IsPopupButton,
                pActionType = pActionType,
                IsPopupAutoLocation = IsPopupAutoLocation,
                IsPopupFullScreen = IsPopupFullScreen,
                pScrollBarVisibility = pScrollBarVisibility,
                pPassBackKey = ParentTypeKey
            });

            //clear after send
            if (pViewType != typeof(View.Popup.PopupActionByView) && pViewType != typeof(View.Popup.PopupUserCardReaderView)) {
                Authorized = null;
            }

            return _rtnResult;
        }

        public bool CreatePopupCustom(Type pViewType, string pRtnToken, ModelBase pParam, bool IsPopupButton = false, ActionType pActionType = ActionType.NONE,
                bool IsPopupAutoLocation = true, bool IsPassAuthorized = true, bool IsPopupFullScreen = false, ScrollBarVisibility pScrollBarVisibility = ScrollBarVisibility.Auto,
                string pTitleBarText = "") {
            bool _rtnResult = true;

            if (pViewType != typeof(View.Popup.PopupActionByView) && pViewType != typeof(View.Popup.PopupUserCardReaderView)) {
                Messenger.Default.Register<Model.PopupReturnMessage>(this, pRtnToken, m => {
                    Messenger.Default.Unregister<Model.PopupReturnMessage>(this, pRtnToken);

                    if (m.pResult == PopupResultType.Success) {
                        _rtnResult = true;
                    } else {
                        _rtnResult = false;
                    }

                    OnChild_Closed(m.pFunctionCd, m.pResult, m.pResultModel);
                });
            }

            Messenger.Default.Send(new Model.FunctionMessage {
                pViewType = pViewType,
                pRtnToken = pRtnToken,
                pParam = pParam,
                pAuthorized = IsPassAuthorized ? Authorized : null,
                pParentTypeKey = TypeKey,
                pCallMethod = CallMethod.Popup,
                IsPopupButton = IsPopupButton,
                // Create Window with Custom TitleBar
                IsPopupCustomTitleBar = true,
                pTitleBarText = pTitleBarText,

                pActionType = pActionType,
                IsPopupAutoLocation = IsPopupAutoLocation,
                IsPopupFullScreen = IsPopupFullScreen,
                pScrollBarVisibility = pScrollBarVisibility,
                pPassBackKey = ParentTypeKey
            });

            //clear after send
            if (pViewType != typeof(View.Popup.PopupActionByView) && pViewType != typeof(View.Popup.PopupUserCardReaderView)) {
                Authorized = null;
            }

            return _rtnResult;
        }


        public bool CreatePopup(string pLibraryName, string pNamespace, string pRtnToken, ModelBase pParam, bool IsPopupButton = false, ActionType pActionType = ActionType.NONE, bool IsPopupAutoLocation = true, bool IsPassAuthorized = true) {
            bool _RtnResult = true;

            Messenger.Default.Register<Model.PopupReturnMessage>(this, pRtnToken, m => {
                Messenger.Default.Unregister<Model.PopupReturnMessage>(this, pRtnToken);

                if (m.pResult == PopupResultType.Success) {
                    _RtnResult = true;
                } else {
                    _RtnResult = false;
                }

                OnChild_Closed(m.pFunctionCd, m.pResult, m.pResultModel);
            });

            Messenger.Default.Send(new Model.FunctionMessage {
                pLibraryName = pLibraryName,
                pNamespace = pNamespace,
                pRtnToken = pRtnToken,
                pParam = pParam,
                pAuthorized = IsPassAuthorized ? Authorized : null,
                pParentTypeKey = TypeKey,
                pCallMethod = CallMethod.Popup,
                IsPopupButton = IsPopupButton,
                pActionType = pActionType,
                IsPopupAutoLocation = IsPopupAutoLocation//,
                //pPassBackKey = ParentTypeKey
            });

            //clear after send
            Authorized = null;

            return _RtnResult;
        }

        public bool CreatePopupDetail(Type pViewType, string pRtnToken, ModelBase pParam, bool IsPopupButton = false, ActionType pActionType = ActionType.NONE, bool IsPopupAutoLocation = true, bool IsPassAuthorized = true) {
            bool _rtnResult = true;

            this._parentPopup = this;

            if (pViewType != typeof(View.Popup.PopupActionByView) && pViewType != typeof(View.Popup.PopupUserCardReaderView)) {
                Messenger.Default.Register<Model.PopupReturnMessage>(this, pRtnToken, m => {
                    Messenger.Default.Unregister<Model.PopupReturnMessage>(this, pRtnToken);

                    if (m.pResult == PopupResultType.Success) {
                        _rtnResult = true;
                    } else {
                        _rtnResult = false;
                    }
                    OnChild_Closed(m.pFunctionCd, m.pResult, m.pResultModel);

                });
            }

            Messenger.Default.Send(new Model.FunctionMessage {
                pViewType = pViewType,
                pRtnToken = pRtnToken,
                pParam = pParam,
                pAuthorized = IsPassAuthorized ? Authorized : null,
                pParentTypeKey = TypeKey,
                pCallMethod = CallMethod.Popup,
                IsPopupButton = IsPopupButton,
                pActionType = pActionType,
                IsPopupAutoLocation = IsPopupAutoLocation,
                pPassBackKey = ParentTypeKey

            });


            //clear after send
            if (pViewType != typeof(View.Popup.PopupActionByView) && pViewType != typeof(View.Popup.PopupUserCardReaderView)) {
                Authorized = null;
            }

            return _rtnResult;
        }

        public void CreatePage(string pLibraryName, string pNamespace, string pMenuFunctionCd, ModelBase pParam, ActionType pActionType = ActionType.NONE, bool IsPassAuthorized = true) {
            Messenger.Default.Send(new Model.FunctionMessage {
                pLibraryName = pLibraryName,
                pNamespace = pNamespace,
                pRtnToken = TypeKey,
                pParam = pParam,
                pAuthorized = IsPassAuthorized ? Authorized : null,
                pParentTypeKey = TypeKey,
                pCallMethod = CallMethod.Page,
                pActionType = pActionType,
                pMenuFunctionCd = pMenuFunctionCd//,
                //pPassBackKey = ParentTypeKey
            });

            //clear after send
            Authorized = null;
        }

        public bool CreateFlowPopup(string pLibraryName, string pNamespace, string pRtnToken, FlowModel pFlowParam, ModelBase pParam, ActionType pActionType = ActionType.NONE, bool IsPassAuthorized = true) {
            bool _RtnResult = true;

            Messenger.Default.Register<Model.PopupReturnMessage>(this, pRtnToken, m => {
                Messenger.Default.Unregister<Model.PopupReturnMessage>(this, pRtnToken);

                if (m.pResult == PopupResultType.Success) {
                    _RtnResult = true;
                } else {
                    _RtnResult = false;
                }

                OnChild_Closed(m.pFunctionCd, m.pResult, m.pResultModel);
            });

            Messenger.Default.Send(new Model.FunctionMessage {
                pLibraryName = pLibraryName,
                pNamespace = pNamespace,
                pRtnToken = pRtnToken,
                pFlowParam = pFlowParam,
                pParam = pParam,
                pAuthorized = IsPassAuthorized ? Authorized : null,
                pParentTypeKey = TypeKey,
                pCallMethod = CallMethod.FlowPopup,
                IsPopupButton = true,
                pActionType = pActionType//,
                                         // pPassBackKey = ParentTypeKey
            });

            //clear after send
            Authorized = null;

            return _RtnResult;
        }

        public void Set_FlowPage(FlowModel pFlowModel, bool pIsRefresh = false, int? pSpNextSeq = null) {
            //Send message to Flow to asign next step.

            Messenger.Default.Send(new FlowMessage { pSpNextSeq = pSpNextSeq, pIsRefresh = pIsRefresh, pFlowModel = pFlowModel });
        }

        #region Special Popup

        public void CreatePopup_AgentSummary(string pAgentCodeIn) {
            Messenger.Default.Send(new Model.FunctionMessage {
                pLibraryName = "RollsMary.Agent.dll",
                //pNamespace = !string.IsNullOrEmpty(SysInfo.mSysTable.Where(x => x.wItemCode == "IS_SHOW_CRM_DASHBOARD" && x.wType == "SYS" && x.wValue == "Y").Select(s => s.wValue).FirstOrDefault() ?? "") ?
                //    "RollsMary.Agent.View.CRMDashboardView" : "RollsMary.Agent.View.AgentSummaryView",
                pNamespace = "RollsMary.Agent.View.AgentSummaryMainView",
                pRtnToken = "",
                pAuthorized = null,
                pParentTypeKey = TypeKey,
                pCallMethod = CallMethod.Popup,
                IsPopupButton = true,
                pActionType = ActionType.NONE,
                IsPopupAutoLocation = false,
                pScrollBarVisibility = ScrollBarVisibility.Disabled,
                //IsFixedHeight = true, //Fix  Popup 可以跟番果 main page location (dual mon)
                IsPopupFullScreen = true,
                pParam = new ModelBase() { bAgentCodeIn = pAgentCodeIn }
            });
        }

        public void CreatePopup_IOU(string pRefNo) {
            if (SysInfo.GetLoginInfoSysParam("IS_ENABLE_MARKERV2", "") == "Y") {
                Messenger.Default.Send(new Model.FunctionMessage {
                    pLibraryName = "RollsMary.Marker.dll",
                    pNamespace = LoginInfo.wIsDICJ ? "RollsMary.Marker.View.MarkerDtlV2_DICJView" : "RollsMary.Marker.View.MarkerDtlV2View",
                    pRtnToken = "",
                    pAuthorized = null,
                    pParentTypeKey = TypeKey,
                    pCallMethod = CallMethod.Popup,
                    IsPopupButton = true,
                    pActionType = ActionType.NONE,
                    IsPopupAutoLocation = false,
                    pParam = new ModelBase() { bRefNo = pRefNo, bFunctionCd = "MARKERDTLV2", bActionType = ActionType.EDIT }
                });
            } else {
                Messenger.Default.Send(new Model.FunctionMessage {
                    pLibraryName = "RollsMary.Marker.dll",
                    pNamespace = "RollsMary.Marker.View.MarkerDtlView",
                    pRtnToken = "",
                    pAuthorized = null,
                    pParentTypeKey = TypeKey,
                    pCallMethod = CallMethod.Popup,
                    IsPopupButton = true,
                    pActionType = ActionType.NONE,
                    IsPopupAutoLocation = false,
                    pParam = new ModelBase() { bRefNo = pRefNo, bPageActionType = 'U', bActionType = ActionType.EDIT }
                });
            }
        }

        public void CreatePopup_SIOU(string pRefNo) {
            if (SysInfo.GetLoginInfoSysParam("IS_ENABLE_MARKERV2", "") == "Y") {
                Messenger.Default.Send(new Model.FunctionMessage {
                    pLibraryName = "RollsMary.Marker.dll",
                    pNamespace = LoginInfo.wIsDICJ ? "RollsMary.Marker.View.MarkerDtlV2_DICJView" : "RollsMary.Marker.View.MarkerDtlV2View",
                    pRtnToken = "",
                    pAuthorized = null,
                    pParentTypeKey = TypeKey,
                    pCallMethod = CallMethod.Popup,
                    IsPopupButton = true,
                    pActionType = ActionType.NONE,
                    IsPopupAutoLocation = false,
                    pParam = new ModelBase() { bRefNo = pRefNo, bFunctionCd = pRefNo.StartsWith("FS") ? "MARKERDTLV2_F" : "MARKERDTLV2_Y", bActionType = ActionType.EDIT }
                });
            } else {
                Messenger.Default.Send(new Model.FunctionMessage {
                    pLibraryName = "RollsMary.Marker.dll",
                    pNamespace = "RollsMary.Marker.View.SpecialMarkerDtlView",
                    pRtnToken = "",
                    pAuthorized = null,
                    pParentTypeKey = TypeKey,
                    pCallMethod = CallMethod.Popup,
                    IsPopupButton = true,
                    pActionType = ActionType.NONE,
                    IsPopupAutoLocation = false,
                    pParam = new ModelBase() { bRefNo = pRefNo, bPageActionType = 'U', bActionType = ActionType.EDIT }
                });
            }
        }

        public void CreatePopup_Capital(string pRefNo) {
            string FunctionCd = pRefNo.StartsWith("MI") ? ViewModelCode.CAPITALTRAN_M_DTL : ViewModelCode.CAPITALTRAN_H_DTL;

            Messenger.Default.Send(new Model.FunctionMessage {
                pLibraryName = "RollsMary.Store.dll",
                pNamespace = "RollsMary.Store.View.CapitalTranDtlView",
                pRtnToken = "",
                pAuthorized = null,
                pParentTypeKey = TypeKey,
                pCallMethod = CallMethod.Popup,
                IsPopupButton = true,
                pActionType = ActionType.NONE,
                IsPopupAutoLocation = false,
                pParam = new ModelBase() { bRefNo = pRefNo, bFunctionCd = FunctionCd, bPageActionType = 'U', bActionType = ActionType.EDIT }
            });
        }

        public void CreatePopup_Chip(string pRefNo) {
            Messenger.Default.Send(new Model.FunctionMessage {
                pLibraryName = "RollsMary.Store.dll",
                pNamespace = "RollsMary.Store.View.ChipTranDtlView",
                pRtnToken = "",
                pAuthorized = null,
                pParentTypeKey = TypeKey,
                pCallMethod = CallMethod.Popup,
                IsPopupButton = true,
                pActionType = ActionType.NONE,
                IsPopupAutoLocation = false,
                pParam = new FinancialCentreModel() { bRefNo = pRefNo, bFunctionCd = ViewModelCode.CHIPTRAN_I_DTL, pDisplayType = FinancialDisplayType.CHIP_I_DEPOSIT, bPageActionType = 'U', bActionType = ActionType.EDIT }
            });
        }

        public void CreatePopup_AgentContact(string pAgentCodeIn) {
            Messenger.Default.Send(new Model.FunctionMessage {
                pLibraryName = "RollsMary.Agent.dll",
                pNamespace = "RollsMary.Agent.View.Popup.PopupAgentContactListView",
                pRtnToken = "",
                pAuthorized = null,
                pParentTypeKey = TypeKey,
                pCallMethod = CallMethod.Popup,
                IsPopupButton = true,
                pActionType = ActionType.NONE,
                IsPopupAutoLocation = false,
                pScrollBarVisibility = ScrollBarVisibility.Disabled,
                IsPopupFullScreen = false,
                pParam = new ModelBase() { bAgentCodeIn = pAgentCodeIn }
            });

        }

        public void CreatePopup_List(PopupListModel pListModel) {
            Messenger.Default.Send(new FunctionMessage {
                pViewType = typeof(PopupListView),
                pRtnToken = "",
                pParam = pListModel,
                pAuthorized = Authorized,
                pParentTypeKey = TypeKey,
                pCallMethod = CallMethod.Popup,
                IsPopupButton = true,
                pActionType = ActionType.NONE,
                IsPopupAutoLocation = true
            });
        }

        public async void CreatePopup_TransferAllTran(string pGuid, string pType = "CENTRE") {
            GetTransferAllTranRp _rp = await _repository.GetTransferAllTranAsync(new GetByGUIDRt() { pGuid = pGuid });

            if (_rp.wRecordCount > 0) {
                CreatePopup(typeof(PopupTransferAllTranView), "Pop_TransferAllTran", new ModelBase() { bData = new ObservableCollection<GetTransferAllTranResult>(_rp.wLst), bGuid = pGuid, bType = pType }, true);

                //var _GridView = new GridView();
                //GridViewColumn _Col_wAgentCode = new GridViewColumn { Header = Lang.global_txtAgent, CellTemplate = Application.Current.FindResource("Template_AgentCode") as DataTemplate };
                //GridViewColumn _Col_wRemark = new GridViewColumn { Header = Lang.wRemark, CellTemplate = Application.Current.FindResource("Template_Remark") as DataTemplate };
                //GridViewColumn _Col_wSysRemark = new GridViewColumn { Header = Lang.wInternalRemark, CellTemplate = Application.Current.FindResource("Template_SysRemark") as DataTemplate };

                //GridViewColumn _Col_wRefNo = new GridViewColumn { Header = Lang.wRefNo, DisplayMemberBinding = new Binding("wRefNo") };
                //GridViewColumn _Col_AgentName = new GridViewColumn { Header = Lang.wAgentCName, DisplayMemberBinding = new Binding("wAgentCName") };
                //GridViewColumn _Col_wCustName = new GridViewColumn { Header = Lang.wCustName, DisplayMemberBinding = new Binding("wCustName") };
                //GridViewColumn _Col_wCompCName = new GridViewColumn { Header = Lang.wComp, DisplayMemberBinding = new Binding("wCompCName") };

                //GridViewColumn _Col_wTranName = new GridViewColumn { Header = Lang.wTranName, DisplayMemberBinding = new Binding("wTransferName") };

                //GridViewColumn _Col_wCurDateTime = new GridViewColumn { Header = Lang.wCurDateTime, DisplayMemberBinding = new Binding("wCurDateTime") { StringFormat = ConstantString.STR_DATETIME } };

                //GridViewColumn _Col_wCurrCode = new GridViewColumn { Header = Lang.global_txtCurrCode, DisplayMemberBinding = new Binding("wCurrCode") { Converter = new OptionConverter(), ConverterParameter = Share.Global.OptionLst.CurrCodeLst.Options } };

                //GridViewColumn _Col_wTranType = new GridViewColumn { Header = Lang.global_txtTypeCode, DisplayMemberBinding = new Binding("wTranType") { Converter = new OptionConverter(), ConverterParameter = Share.Global.OptionLst.TranTypeLst.Options } };
                //GridViewColumn _Col_wStoreType = new GridViewColumn { Header = Lang.global_txtTypeCode, DisplayMemberBinding = new Binding("wSubType") { Converter = new OptionConverter(), ConverterParameter = Share.Global.OptionLst.ChipStoreTypeLst.Options_ALL } };

                //GridViewColumn _Col_wAmount = new GridViewColumn { Header = Lang.global_txtAmount10k, DisplayMemberBinding = new Binding("wAmount") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = new Amount10kConvertor() } };
                //GridViewColumn _Col_wPenalty = new GridViewColumn { Header = Lang.global_txtPenaltyAmt10K, DisplayMemberBinding = new Binding("wPenalty") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = new Amount10kConvertor() } };

                //_GridView.Columns.Add(_Col_wCurDateTime);
                //_GridView.Columns.Add(_Col_wCompCName);
                //_GridView.Columns.Add(_Col_wTranName);
                //_GridView.Columns.Add(_Col_wTranType);

                //_GridView.Columns.Add(_Col_wAgentCode);
                //_GridView.Columns.Add(_Col_AgentName);
                //_GridView.Columns.Add(_Col_wCustName);

                //_GridView.Columns.Add(_Col_wCurrCode);
                //_GridView.Columns.Add(_Col_wAmount);
                //_GridView.Columns.Add(_Col_wPenalty);
                //_GridView.Columns.Add(_Col_wStoreType);
                //_GridView.Columns.Add(_Col_wRefNo);

                //_GridView.Columns.Add(_Col_wRemark);
                //_GridView.Columns.Add(_Col_wSysRemark);

                //PopupListModel pListModel = new PopupListModel() {
                //    pView = _GridView,
                //    pDataSet = new List<object>(_rp.wLst)
                //};

                //Messenger.Default.Send(new Model.FunctionMessage {
                //    pViewType = typeof(View.Popup.PopupListView),
                //    pRtnToken = "",
                //    pParam = pListModel,
                //    pAuthorized = Authorized,
                //    pParentTypeKey = TypeKey,
                //    pCallMethod = CallMethod.Popup,
                //    IsPopupButton = true,
                //    pActionType = ActionType.NONE,
                //    IsPopupAutoLocation = true
                //});
            } else {
                ShowMessage(DialogType.Information, Lang.global_txtNotSupport);
            }
        }

        public void CreatePopup_DevGrid(PopupDevGridModel pDevGridModel) {
            Messenger.Default.Send(new FunctionMessage {
                pViewType = typeof(PopupDevGridView),
                pRtnToken = "",
                pParam = pDevGridModel,
                pAuthorized = Authorized,
                pParentTypeKey = TypeKey,
                pCallMethod = CallMethod.Popup,
                IsPopupButton = true,
                pActionType = ActionType.NONE,
                IsPopupAutoLocation = true
            });
        }

        public void CreatePopup_DevTreeList(PopupDevGridModel pDevGridModel) {
            Messenger.Default.Send(new Model.FunctionMessage {
                pViewType = typeof(PopupDevTreeListView),
                pRtnToken = "",
                pParam = pDevGridModel,
                pAuthorized = Authorized,
                pParentTypeKey = TypeKey,
                pCallMethod = CallMethod.Popup,
                IsPopupButton = true,
                pActionType = ActionType.NONE,
                IsPopupAutoLocation = true
            });
        }

        public async void CreatePopup_AgentRemark(string wAgentCodeIn, GetAgentRemarkHisForAgentSummayResult[] AgentRemarkList) {

            var _Task_agentlabel = _repository.GetAgentLabelAsync(new GetAgentLabelRt() { pAgentCodeIn = wAgentCodeIn, pType = "AGENTSUMMARY", pLang = "zh-TW", pDept = LoginInfo.wDept });
            var _Task_agentlabelMD = _repository.GetAgentLabelMDAsync(new GetAgentLabelMDRt() { pAgentCodeIn = wAgentCodeIn, pFunctionCd = "AGENT_SUMMARY", pLang = "zh-TW" });

            await Task.WhenAll(_Task_agentlabel, _Task_agentlabelMD);

            GetAgentLabelRp _u = await _Task_agentlabel;
            GetAgentLabelMDRp _umd = await _Task_agentlabelMD;

            if (_u.msg == "OK" && _umd.msg == "OK") {
                List<GetAgentLabelResult> _aglst = _u.wLst.ToList();

                if (_umd.wRecordCount > 0 && _umd.wLst.Where(q => q.wLabel == "HIGHLY_VALUED").Count() > 0) {
                    var hv = _umd.wLst.Where(q => q.wLabel == "HIGHLY_VALUED").FirstOrDefault();

                    _aglst.Add(new GetAgentLabelResult() {
                        wAgentCodeIn = wAgentCodeIn,
                        wLabel = hv.wLabel,
                        wColorA = hv.wColorA,
                        wColorB = hv.wColorB,
                        wSeq = 10000,
                        wTitle = hv.wTitle,
                        wTextColor = hv.wTextColor

                    });
                }

                if (_aglst.Count() > 0 || AgentRemarkList.Length > 0) {
                    CreatePopup(typeof(PopupRemarkView), string.Empty, new ModelBase() { bData = new AgentRemarkPopupMessage() { AgentRemarkHisLst = AgentRemarkList.ToList(), AgentLabelList = _aglst }, bAgentCodeIn = wAgentCodeIn });
                }
            } else {
                var msg = (_u.msg == "OK" ? "" : _u.msg) + "  " + (_umd.msg == "OK" ? "" : _umd.msg);
                ShowMessage(DialogType.Error, msg);
            }
        }

        public void CreatePopup_MDAgentInfo(string pAgentCodeIn) {
            Messenger.Default.Send(new Model.FunctionMessage {
                pLibraryName = "RollsMary.Marketing.dll",
                pNamespace = "RollsMary.Marketing.View.MDAgentInfoDtlView",
                pRtnToken = "",
                pAuthorized = null,
                pParentTypeKey = TypeKey,
                pCallMethod = CallMethod.Popup,
                IsPopupButton = true,
                pActionType = ActionType.INSERT,
                IsPopupAutoLocation = false,
                pScrollBarVisibility = ScrollBarVisibility.Disabled,
                IsPopupFullScreen = true,
                pParam = new ModelBase() { bAgentCodeIn = pAgentCodeIn }
            });
        }


        private Share.Helper.Converters.Amount10kConvertor __converter_10K = new Share.Helper.Converters.Amount10kConvertor();
        public async void CreatePopCapital_FreezeSource(long pIOURid, string pRefNo) {
            GetCapitalTran_FreezeSourceRp _u = await _repository.GetCapitalTran_FreezeSourceAsync(new GetCapitalTran_FreezeSourceRt() {
                pRowID = pIOURid,
                pRefNo = pRefNo
            });

            if (_u.msg == "OK") {
                if (_u.wRecordCount > 0) {

                    GridViewColumn _Col_wAgentCodeIn_Display = new GridViewColumn { Header = Lang.global_txtAgent, CellTemplate = Application.Current.FindResource("Template_AgentCodeIn_Display") as DataTemplate };
                    GridViewColumn _Col_wCompCName = new GridViewColumn { Header = Lang.wComp, DisplayMemberBinding = new Binding("wCompCName") };
                    GridViewColumn _Col_wCurDateTime = new GridViewColumn { Header = Lang.wCurDateTime, DisplayMemberBinding = new Binding("wCurDateTime") { StringFormat = ConstantString.STR_DATETIME } };
                    GridViewColumn _Col_wCName = new GridViewColumn { Header = Lang.txtAgentName, DisplayMemberBinding = new Binding("wCName") };
                    GridViewColumn _Col_wRefNo_Text = new GridViewColumn { Header = Lang.wRefNo, DisplayMemberBinding = new Binding("wRefNo") };

                    GridViewColumn _Col_wLocation = new GridViewColumn { Header = Lang.MD_txtWithDraw + Lang.txtLocation, DisplayMemberBinding = new Binding("wLocation") { Converter = new OptionConverter(), ConverterParameter = Share.Global.OptionLst.LocationLst.Options } };

                    GridViewColumn _Col_wCurrCode = new GridViewColumn { Header = Lang.global_txtIOUFreeze + Lang.global_txtCurrCode, DisplayMemberBinding = new Binding("wCurrCode") { Converter = new OptionConverter(), ConverterParameter = Share.Global.OptionLst.CurrCodeLst.Options } };
                    GridViewColumn _Col_wCurrCode_Org = new GridViewColumn { Header = Lang.MD_txtWithDraw + Lang.global_txtCurrCode, DisplayMemberBinding = new Binding("wCurrCode_Org") { Converter = new OptionConverter(), ConverterParameter = Share.Global.OptionLst.CurrCodeLst.Options } };

                    GridViewColumn _Col_wAmount = new GridViewColumn { Header = Lang.wAmount, DisplayMemberBinding = new Binding("wAmount") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
                    GridViewColumn _Col_wAmount_Org = new GridViewColumn { Header = Lang.wAmount, DisplayMemberBinding = new Binding("wAmount_Org") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };

                    GridViewColumn _Col_wRemark = new GridViewColumn { Header = Lang.wRemark, CellTemplate = Application.Current.FindResource("Template_Remark") as DataTemplate };
                    GridViewColumn _Col_wSysRemark = new GridViewColumn { Header = Lang.wSysRemark, CellTemplate = Application.Current.FindResource("Template_SysRemark") as DataTemplate };

                    var _GridView = new GridView();

                    _GridView.Columns.Add(_Col_wCompCName);
                    _GridView.Columns.Add(_Col_wCurDateTime);
                    _GridView.Columns.Add(_Col_wAgentCodeIn_Display);
                    _GridView.Columns.Add(_Col_wCName);
                    _GridView.Columns.Add(_Col_wRefNo_Text);
                    _GridView.Columns.Add(_Col_wCurrCode_Org);
                    _GridView.Columns.Add(_Col_wLocation);
                    _GridView.Columns.Add(_Col_wAmount_Org);
                    _GridView.Columns.Add(_Col_wCurrCode);
                    _GridView.Columns.Add(_Col_wAmount);
                    _GridView.Columns.Add(_Col_wRemark);
                    _GridView.Columns.Add(_Col_wSysRemark);


                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = new List<object>(_u.wLst),
                        pDataSet_Summary = new List<PopupList_Summary>() { },
                        pTitle = Lang.txtDetailInfo
                    });
                }
            }

        }

        #endregion Special Popup

        #endregion PopUp Function
    }
}