using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.View;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper.Converters;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using RollsMary.Store.Service;
using RollsMary.Store.StoreService;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Reflection;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Data;
using System.Windows.Input;
using System.Windows.Media;

namespace RollsMary.Store.ViewModel {
    public class GroupMarkerInfoViewModel : ViewModelBase {

        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<GroupMarkerInfoViewModel>(TypeKey);
        }

        #region private properties
        private IStoreRepository __repository;
        private Amount10kConvertor __converter_10K = new Share.Helper.Converters.Amount10kConvertor();

        #endregion private properties

        public GroupMarkerInfoViewModel(IStoreRepository repository) {
            this.__repository = repository;
        }

        #region getters and setters
        //private RollsMary.Base.ViewModel.UserControls.UcAgentViewModel _UcAgentCodeVM;
        //public RollsMary.Base.ViewModel.UserControls.UcAgentViewModel UcAgentCodeVM {
        //    get {
        //        //Load when using control
        //        if (_UcAgentCodeVM == null) {
        //            _UcAgentCodeVM = new RollsMary.Base.ViewModel.UserControls.UcAgentViewModel(this.FunctionCd);
        //            _UcAgentCodeVM.IncludeTerminate = "I";
        //        }
        //        return _UcAgentCodeVM;
        //    }
        //}

        private GetGroupMarkerInfo_ByAgentResult __GroupMarkerInfo;
        public GetGroupMarkerInfo_ByAgentResult GroupMarkerInfo {
            get { return __GroupMarkerInfo; }
            set {
                Set(() => GroupMarkerInfo, ref __GroupMarkerInfo, value);
            }
        }

        private ObservableCollection<GetRollTranForGroupMarkerInfoResult> __RollingTranData;
        public ObservableCollection<GetRollTranForGroupMarkerInfoResult> RollingTranData { get { return __RollingTranData; } set { Set(() => RollingTranData, ref __RollingTranData, value); } }

        private BaseCore _currentView;

        public BaseCore CurrentView {
            get { return _currentView; }
            set {
                Set(() => CurrentView, ref _currentView, value);
            }
        }

        private GetRollTranForGroupMarkerInfoResult _selectedRollTran;
        public GetRollTranForGroupMarkerInfoResult selectedRollTran {
            get { return _selectedRollTran; }
            set {

                Set(() => selectedRollTran, ref _selectedRollTran, value);

                if (selectedRollTran != null) {
                    SetSelectedRollTran();
                }
            }
        }

        #endregion

        #region Command

        private ICommand __EditCreditCommand;

        public ICommand EditCreditCommand {
            get {
                if (__EditCreditCommand == null) {
                    __EditCreditCommand = new RelayCommand(OnEditCredit);
                }
                return __EditCreditCommand;
            }
        }

        private ICommand __AddRollingtCommand;

        public ICommand AddRollingtCommand {
            get {
                if (__AddRollingtCommand == null) {
                    __AddRollingtCommand = new RelayCommand(OnAddRolling);
                }
                return __AddRollingtCommand;
            }
        }

        private ICommand __PopPageCommand;

        public ICommand PopPageCommand {
            get {
                if (__PopPageCommand == null) {
                    __PopPageCommand = new RelayCommand(OnPopPage);
                }
                return __PopPageCommand;
            }
        }

        #endregion

        #region public function

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.GROUP_MARKER_INFO;
            TitleName = Lang.typeGROUP_MARKER_INFO_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {
            if (ParamIn != null) {

                LoadRollTranData(ParamIn.bAgentCodeIn, LoginInfo.wCompNo);
                LoadGroupMarkerInfo(ParamIn.bAgentCodeIn, LoginInfo.wCompNo, LoginInfo.wYearMth);

                Create_NewView(ActionType.INSERT, ParamIn.bFlowCd);

                base.Preload();
            }
        }

        public override bool Before_SaveCommand() {
            return ((ViewModelBase)CurrentView.DataContext).Before_SaveCommand();
        }

        public override bool Before_SavePrintCommand() {
            return ((ViewModelBase)CurrentView.DataContext).Before_SavePrintCommand();
        }

        public override void Run_SaveCommand() {
            ((ViewModelBase)CurrentView.DataContext).AssignUpdateUserRid = UpdateUserRid ?? 0;
            ((ViewModelBase)CurrentView.DataContext).Run_SaveCommand();
        }
        public override void Run_SavePrintCommand() {
            ((ViewModelBase)CurrentView.DataContext).AssignUpdateUserRid = UpdateUserRid ?? 0;
            ((ViewModelBase)CurrentView.DataContext).Run_SavePrintCommand();

            LoadRollTranData(ParamIn.bAgentCodeIn, LoginInfo.wCompNo);
            LoadGroupMarkerInfo(ParamIn.bAgentCodeIn, LoginInfo.wCompNo, LoginInfo.wYearMth);
        }

        public override void Run_ResetCommand() {
            ((ViewModelBase)CurrentView.DataContext).Run_ResetCommand();
        }


        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            LoadRollTranData(ParamIn.bAgentCodeIn, LoginInfo.wCompNo);
            LoadGroupMarkerInfo(ParamIn.bAgentCodeIn, LoginInfo.wCompNo, LoginInfo.wYearMth);
        }
        #endregion

        #region private funciton

        private void SetSelectedRollTran() {
            ViewModelBase _dc = ((ViewModelBase)CurrentView.DataContext);

            Type _VMType = Type.GetType("RollsMary.Rolling.ViewModel.CounterRollingViewModel" + "," + Assembly.LoadFrom(SysInfo.ApplicationPath + "RollsMary.Rolling.dll"));
            PropertyInfo _UcAgentVM_Info = _VMType.GetProperty("UcAgentVM");
            PropertyInfo _UcWriteTempCardVM_Info = _VMType.GetProperty("UcWriteTempCardVM");
            PropertyInfo _UcCompanyCurrVM_Info = _VMType.GetProperty("UcCompanyCurrVM");

            UcAgentViewModel UcAgentVM = _UcAgentVM_Info.GetValue(_dc) as UcAgentViewModel;

            if (UcAgentVM.AgentData == null || UcAgentVM.AgentData.wAgentCodeIn != selectedRollTran.wAgentCodeIn || UcAgentVM.wCardCode != selectedRollTran.wCardCode) {
                UcAgentVM.IsLoadingAgentInfo = true;
                UcAgentVM.wAgentCode = selectedRollTran.wAgentCode;
                UcAgentVM.wCardCode = selectedRollTran.wCardCode;
                UcAgentVM.wAgentCodeIn = selectedRollTran.wAgentCodeIn; //This is will fire GetAgentInfo()

                UcWriteTempCardViewModel UcWriteTempCardVM = _UcWriteTempCardVM_Info.GetValue(_dc) as UcWriteTempCardViewModel;
                UcWriteTempCardVM.wCardCode = selectedRollTran.wCardCode;
                UcWriteTempCardVM.wAgentCode = selectedRollTran.wAgentCode;
                UcWriteTempCardVM.wCName = selectedRollTran.wCName;
                if (UcAgentVM.AgentData != null)
                    UcWriteTempCardVM.wCardNo = UcAgentVM.AgentData.wCardNo;
            }
            //wOperateRefNo = selectedRollTran.wOperateRefNo;
            //wForeignRefNo = selectedRollTran.wForeignRefNo;
            //wBPlayRefNo = selectedRollTran.wBPlayRefNo;

            UcCompanyViewModel UcCompanyCurrVM = _UcCompanyCurrVM_Info.GetValue(_dc) as UcCompanyViewModel;
            UcCompanyCurrVM.wCurrCode = selectedRollTran.wCurrCode;

            _VMType.GetProperty("wChipCode").SetValue(_dc, selectedRollTran.wChipCode);
            _VMType.GetProperty("wPlayType").SetValue(_dc, selectedRollTran.wPlayType);
            _VMType.GetProperty("wShowType").SetValue(_dc, selectedRollTran.wShowType);
            _VMType.GetProperty("wIsLocalCapital").SetValue(_dc, selectedRollTran.wIsLocalCapital);
            _VMType.GetProperty("wRollCombo").SetValue(_dc, selectedRollTran.wChipCode + "|" + selectedRollTran.wCurrCode);
            //_VMType.GetProperty("wTelbSessionID").SetValue(_dc, ((FlowModel)ParamIn).pSessionID);

            MethodInfo _ResetDetail_Info = _VMType.GetMethod("ResetDetail");
            _ResetDetail_Info.Invoke(_dc, new object[] { });

            //wChipCode = selectedRollTran.wChipCode;
            //wPlayType = selectedRollTran.wPlayType;
            //wIsLocalCapital = selectedRollTran.wIsLocalCapital ?? 'N';
            // Replaced by rolltran one, so that can read dtl async
            //if (RollingTranDtlData != null) {
            //    if (RollingTranDtlData.Count > 0) {
            //        wIsLocalCapital = RollingTranDtlData.OrderBy(q => q.wSeqNo).FirstOrDefault().wIsLocalCapital;
            //    }
            //}

            //wRollCombo = selectedRollTran.wChipCode + "|" + selectedRollTran.wCurrCode;
            //ResetDetail();
        }

        private async void LoadGroupMarkerInfo(string pAgentCodeIn, int pCompNo, string pYearMth) {
            try {
                IsBusy = true;

                GetGroupMarkerInfo_ByAgentRt _rt = new GetGroupMarkerInfo_ByAgentRt() {
                    pAgentCodeIn = pAgentCodeIn,
                    pCompNo = pCompNo,
                    pYearMth = pYearMth
                };
                GetGroupMarkerInfo_ByAgentRp _u = await __repository.GetGroupMarkerInfo_ByAgentAsync(_rt);
                if (_u.msg == "OK") {
                    if (_u.wRtn != null) {
                        GroupMarkerInfo = _u.wRtn;

                        GroupMarkerInfo.wWinLossForeground = GroupMarkerInfo.wWinLoss >= 0 ? Brushes.Blue : Brushes.Red;
                    } else {
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private async void LoadRollTranData(string pAgentCodeIn, int pCompNo) {
            try {
                IsBusy = true;

                GetRollTranForGroupMarkerInfoRt _rt = new GetRollTranForGroupMarkerInfoRt() {
                    pAgentCodeIn = pAgentCodeIn,
                    pCompNo = pCompNo
                };
                GetRollTranForGroupMarkerInfoRp _u = await __repository.GetRollTranForGroupMarkerInfoAsync(_rt);
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        List<GetRollTranForGroupMarkerInfoResult> _temp = _u.wLst.ToList();
                        RollingTranData = new ObservableCollection<GetRollTranForGroupMarkerInfoResult>(_temp);
                    } else {
                        RollingTranData = new ObservableCollection<GetRollTranForGroupMarkerInfoResult>();

                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private void OnEditCredit() {
            CreatePopup("RollsMary.Marker.dll", "RollsMary.Marker.View.CreditDtlView", ViewModelCode.CREDITDTL, new ModelBase() { bAgentCodeIn = ParamIn.bAgentCodeIn, bFunctionCd = ViewModelCode.AGENT_SUMMARY }, true, ActionType.EDIT, false);
        }

        private void OnAddRolling() {
            ViewModelBase _dc = ((ViewModelBase)CurrentView.DataContext);

            selectedRollTran = null;
            _dc.Run_SearchCommand();
        }

        private async void OnPopPage() {
            try {
                GetWinLossDtlForGroupMarkerInfoRp _rp = await __repository.GetWinLossDtlForGroupMarkerInfoAsync(new GetWinLossDtlForGroupMarkerInfoRt {
                    pAgentCodeIn = ParamIn.bAgentCodeIn,
                    pYearMth = LoginInfo.wYearMth
                });

                if (_rp.wRecordCount <= 0) {
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    return;
                }

                GridViewColumn _Col_wAgentCardCodeDisplay = new GridViewColumn { Header = Lang.global_txtAgentCardCodeDisplay, CellTemplate = Application.Current.FindResource("Template_AgentCardCodeDisplay") as DataTemplate };
                GridViewColumn _Col_wCompNo = new GridViewColumn { Header = Lang.txtCompany, DisplayMemberBinding = new Binding("wCompNo") { Converter = new StatusToStrConverter(), ConverterParameter = Share.Global.OptionLst.CompanyLst.Options } };
                GridViewColumn _Col_wCurrCode = new GridViewColumn { Header = Lang.global_txtCurrCode, DisplayMemberBinding = new Binding("wCurrCode") { Converter = new StatusToStrConverter(), ConverterParameter = Share.Global.OptionLst.CurrCodeLst.Options } };
                GridViewColumn _Col_wRollAmt = new GridViewColumn { Header = Lang.wRollingAmt, DisplayMemberBinding = new Binding("wRolling") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
                GridViewColumn _Col_wRollKeyAmt = new GridViewColumn { Header = Lang.global_txtCapital10k, DisplayMemberBinding = new Binding("wRollingKey") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
                GridViewColumn _Col_wWinLossAmt = new GridViewColumn { Header = Lang.wWinLoss, DisplayMemberBinding = new Binding("wWinLoss") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
                GridViewColumn _Col_wWinLossHKDAmt = new GridViewColumn { Header = "HKD" + Lang.wWinLoss, DisplayMemberBinding = new Binding("wWinLossHKD") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
                GridViewColumn _Col_wInDateTime = new GridViewColumn { Header = Lang.wInDateTime, DisplayMemberBinding = new Binding("wInDateTime") { StringFormat = ConstantString.STR_DATETIME } };
                GridViewColumn _Col_wOutDateTime = new GridViewColumn { Header = Lang.wOutDateTime, DisplayMemberBinding = new Binding("wOutDateTime") { StringFormat = ConstantString.STR_DATETIME } };
                GridViewColumn _Col_wStatus = new GridViewColumn { Header = Lang.txtStatus, DisplayMemberBinding = new Binding("wStatus") { Converter = new StatusToStrConverter(), ConverterParameter = Share.Global.OptionLst.RollStatusOptLst.Options_Roll } };

                var _GridView = new GridView();

                _GridView.Columns.Add(_Col_wCompNo);
                _GridView.Columns.Add(_Col_wAgentCardCodeDisplay);
                _GridView.Columns.Add(_Col_wInDateTime);
                _GridView.Columns.Add(_Col_wOutDateTime);
                _GridView.Columns.Add(_Col_wCurrCode);
                _GridView.Columns.Add(_Col_wWinLossAmt);
                _GridView.Columns.Add(_Col_wWinLossHKDAmt);
                _GridView.Columns.Add(_Col_wRollAmt);
                _GridView.Columns.Add(_Col_wRollKeyAmt);
                _GridView.Columns.Add(_Col_wStatus);

                List<PopupList_Summary> _lstSummary = new List<PopupList_Summary>();

                var _grplst = _rp.wLst.GroupBy(l => l.wCurrCode)
                    .Select(cl => new {
                        wCurrCode = cl.First().wCurrCode,
                        wWinLoss = cl.Sum(c => c.wWinLoss),
                    }).ToList();


                foreach (var item in _grplst) {
                    _lstSummary.Add(new PopupList_Summary() { Title = SysInfo.CurrencyList.Where(q => q.wCurrCode == item.wCurrCode).Select(s => s.wCName).FirstOrDefault() + Lang.wWinLoss, Value = Convert_10K(item.wWinLoss) });
                }

                CreatePopup_List(new PopupListModel() {
                    pView = _GridView,
                    pDataSet = new List<object>(_rp.wLst),
                    pTitle = Lang.txtDetailInfo,
                    pDataSet_Summary = _lstSummary
                });
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, ex.Message);
            }
        }

        private void __CurrentView_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (e.PropertyName == "SaveStatus") {
                string SaveStatus = sender.GetType().GetProperty("SaveStatus").GetValue(sender).ToString();

                if (SaveStatus == "Success") {
                    LoadRollTranData(ParamIn.bAgentCodeIn, LoginInfo.wCompNo);
                    LoadGroupMarkerInfo(ParamIn.bAgentCodeIn, LoginInfo.wCompNo, LoginInfo.wYearMth);
                }

                selectedRollTran = null;
            }
        }

        private void Set_CurrentView(PopupBindingMessage m) {
            CurrentView = m.pView;
            ((ViewModelBase)m.pView.DataContext).PageActionType = m.pActionType;
            ((ViewModelBase)m.pView.DataContext).IsFlow = true;
            ((ViewModelBase)m.pView.DataContext).IsPopup = true;
            ((ViewModelBase)m.pView.DataContext).ParentWindow = m.pWindow;
            ((ViewModelBase)m.pView.DataContext).ParamIn = m.pParam;
            ((ViewModelBase)m.pView.DataContext).PropertyChanged += __CurrentView_PropertyChanged;
            //((ViewModelBase)m.pView.DataContext).FlowCd = m.pFlowParam.bFlowCd;
            //((ViewModelBase)m.pView.DataContext).PopupAuthorized(m.pAuthorized);
            ((ViewModelBase)m.pView.DataContext).Preload();
            //PageTitle = ((ViewModelBase)m.pView.DataContext).ModuleTitle;
            //ReBindingView();
        }

        private void Create_NewView(ActionType pActionType, string pFlowCd) {
            var _wNamespace = "RollsMary.Rolling.View.CounterRollingView";
            var _wDllName = "RollsMary.Rolling.dll";
            var _wParamInModel = "RollsMary.Rolling.Model.RollingModel";

            //Set BaseCore
            BaseCore _view = null;
            Type _viewtype = Type.GetType(_wNamespace + "," + Assembly.LoadFrom(SysInfo.ApplicationPath + _wDllName));
            _view = (BaseCore)Activator.CreateInstance(_viewtype);

            //Set Param ModelBase
            ModelBase _paramIn = null;
            Type _paramIntype = Type.GetType(_wParamInModel + "," + Assembly.LoadFrom(SysInfo.ApplicationPath + _wDllName));
            _paramIn = (ModelBase)Activator.CreateInstance(_paramIntype);

            //Set Param Out ModelBase
            //Type _paramOuttype = null;
            //if (pActionType == ActionType.INSERT) {
            //    _paramOuttype = Type.GetType(_wParamInModel + "," + Assembly.LoadFrom(SysInfo.ApplicationPath + _wDllName));
            //} else {
            //    _paramOuttype = Type.GetType(_wParamInModel + "," + Assembly.LoadFrom(SysInfo.ApplicationPath + @"RollsMary.Base.dll"));
            //}

            //Fill Value to ParamIn
            //foreach (string item in _Nextfs.wParamInField.Trim().Split(',')) {
            //    string[] _subitem = item.Split('=');

            //    PropertyInfo _ParamIn_propInfo = _paramIntype.GetProperty(_subitem[0]);
            //    PropertyInfo _ParamOut_propInfo = _paramOuttype.GetProperty(_subitem[1]);

            //    if (_ParamIn_propInfo != null && _ParamOut_propInfo != null) {
            //        _ParamIn_propInfo.SetValue(_paramIn, _ParamOut_propInfo.GetValue(pModelData, null));
            //    }
            //}

            //For Action Type
            //PropertyInfo _ParamIn_propInfo_ActionType = _paramIntype.GetProperty("bActionType");
            //_ParamIn_propInfo_ActionType.SetValue(_paramIn, pActionType);

            ////For FlowCd
            //PropertyInfo _ParamIn_propInfo_FlowCd = _paramIntype.GetProperty("bFlowCd");
            //_ParamIn_propInfo_FlowCd.SetValue(_paramIn, "GroupMarker");

            //PropertyInfo _ParamIn_propInfo_AgentCodeIn = _paramIntype.GetProperty("bAgentCodeIn");
            //_ParamIn_propInfo_AgentCodeIn.SetValue(_paramIn, ParamIn.bAgentCodeIn);

            _paramIn.bActionType = pActionType;
            _paramIn.bFlowCd = pFlowCd;
            _paramIn.bAgentCodeIn = ParamIn.bAgentCodeIn;

            // assign wCompNo by reflection, because Store didn't reference Rolling (RollingModel)
            PropertyInfo _ParamIn_propInfo_CompNo = _paramIntype.GetProperty("wCompNo");
            _ParamIn_propInfo_CompNo.SetValue(_paramIn, LoginInfo.wCompNo);

            //Telebet Group Marker
            if (pFlowCd == "TelbGroupMarker") {
                PropertyInfo _ParamIn_propInfo_TelebetSessionID = _paramIntype.GetProperty("wTelebetSessionID");
                _ParamIn_propInfo_TelebetSessionID.SetValue(_paramIn, ((TelebetGroupMarkerModel)ParamIn).pTelebetSessionID);
                PropertyInfo _ParamIn_propInfo_TelebetRid = _paramIntype.GetProperty("wTelebetRid");
                _ParamIn_propInfo_TelebetRid.SetValue(_paramIn, ((TelebetGroupMarkerModel)ParamIn).pTelebetRid);
                PropertyInfo _ParamIn_propInfo_TelbType = _paramIntype.GetProperty("wTelbType");
                _ParamIn_propInfo_TelbType.SetValue(_paramIn, ((TelebetGroupMarkerModel)ParamIn).pTelbType);
                PropertyInfo _ParamIn_propInfo_TelbCustomerID = _paramIntype.GetProperty("wTelbCustomerID");
                _ParamIn_propInfo_TelbCustomerID.SetValue(_paramIn, ((TelebetGroupMarkerModel)ParamIn).pTelbCustomerID);
                PropertyInfo _ParamIn_propInfo_wExtNo = _paramIntype.GetProperty("wExtNo");
                _ParamIn_propInfo_wExtNo.SetValue(_paramIn, ((TelebetGroupMarkerModel)ParamIn).pExtNo);
                PropertyInfo _ParamIn_propInfo_CreditType = _paramIntype.GetProperty("wCreditType");
                _ParamIn_propInfo_CreditType.SetValue(_paramIn, ((TelebetGroupMarkerModel)ParamIn).pCreditType);
                PropertyInfo _ParamIn_propInfo_Amount = _paramIntype.GetProperty("wAmount");
                _ParamIn_propInfo_Amount.SetValue(_paramIn, ((TelebetGroupMarkerModel)ParamIn).pAmount);


            }

            PopupBindingMessage _m = new PopupBindingMessage() {
                pView = _view,
                pWindow = ParentWindow,
                //pFlowParam = __FlowParam,
                pParam = _paramIn,
                IsPopupButton = true,
                pActionType = pActionType
            };

            Set_CurrentView(_m);
        }

        private string Convert_10K(decimal? pvalue) {
            return ((decimal)__converter_10K.Convert(pvalue ?? 0, null, null, null)).ToString(Share.Global.Constants.ConstantString.STR_AMT_FORMAT);
        }

        #endregion
    }
}
