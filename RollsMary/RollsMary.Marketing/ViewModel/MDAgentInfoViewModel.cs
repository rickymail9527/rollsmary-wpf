using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows.Input;
using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Marketing.MarketingService;
using RollsMary.Marketing.Service;
using RollsMary.Marketing.View;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;

namespace RollsMary.Marketing.ViewModel {
    public class MDAgentInfoViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (_UcPagerVM != null) {
                _UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
                _UcPagerVM.Cleanup();
            }

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<MDAgentFollowMovementViewModel>(TypeKey);
        }

        private IMarketingRepository _repository;

        private AuthorizedModel __Authorized = null;

        public MDAgentInfoViewModel(IMarketingRepository pRepository) {
            _repository = pRepository;
            ShowNameColumnCommand = new RelayCommand(OnShowNameColumnCommand);
            ShowIDNoColumnCommand = new RelayCommand(OnShowIDNoColumnCommand);
            ShowBirthDayColumnCommand = new RelayCommand(OnShowBirthDayColumnCommand);
        }

        #region "getters and setters"

        private SearchPanelViewModel _spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (_spvm == null) {
                    _spvm = new SearchPanelViewModel(this.FunctionCd);
                    _spvm.SearchPanelModel = new List<Base.Model.SearchPanelModel>();


                    //編號
                    //_spvm.SearchPanelModel.Add(new SearchPanelModel() {
                    //    pControl = SearchControl.Text1,
                    //    pVisibility = true,
                    //    pSeq = 1,
                    //    pText_Text = Lang.txtNumber,
                    //    pParentPanel = ParentPanel.NormalPanel
                    //});

                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.AgentCode, pSeq = 2, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });

                    //戶口名稱
                    _spvm.SearchPanelModel.Add(new SearchPanelModel() {
                        pControl = SearchControl.Text3,
                        pVisibility = true,
                        pSeq = 3,
                        pText_Text = Lang.txtAgentCName,
                        pParentPanel = ParentPanel.NormalPanel
                    });


                    //ID No
                    _spvm.SearchPanelModel.Add(new SearchPanelModel() {
                        pControl = SearchControl.Text2,
                        pVisibility = true,
                        pSeq = 4,
                        pText_Text = Lang.wIDNo,
                        pParentPanel = ParentPanel.NormalPanel
                    });



                    //部門
                    _spvm.SearchPanelModel.Add(new SearchPanelModel() {
                        pControl = SearchControl.UcList1,
                        pVisibility = true,
                        pSeq = 5,
                        pUcList_ItemList = Share.Global.OptionLst.DepartmentLst.OptionsForRealDeptAll,
                        pUcList_ItemListName = Lang.global_txtDept,
                        pUcList_ShowType = UcListShowType.ComboBox,
                        pParentPanel = ParentPanel.NormalPanel
                    });

                    //組別
                    _spvm.SearchPanelModel.Add(new SearchPanelModel() {
                        pControl = SearchControl.UcList2,
                        pVisibility = true,
                        pSeq = 6,
                        pUcList_ItemList = new List<Option>(),
                        //pUcList_ItemList = LoadTeamOptionList(2),
                        pUcList_ItemListName = Lang.txtTeam,
                        pUcList_ShowType = UcListShowType.ComboBox,
                        pParentPanel = ParentPanel.NormalPanel
                    });
                    //員工
                    _spvm.SearchPanelModel.Add(new SearchPanelModel() {
                        pControl = SearchControl.UcList3,
                        pVisibility = true,
                        pSeq = 7,
                        pUcList_ItemList = new List<Option>(),
                        pUcList_ItemListName = Lang.global_txtTeamMember,
                        pUcList_ShowType = UcListShowType.ComboBox,
                        pParentPanel = ParentPanel.NormalPanel
                    });

                    //有戶口/無戶口
                    //_spvm.SearchPanelModel.Add(new SearchPanelModel {
                    //    pControl = SearchControl.UcList4,
                    //    pSeq = 8,
                    //    pVisibility = true,
                    //    pParentPanel = ParentPanel.NormalPanel,
                    //    pUcList_ItemList = Share.Global.OptionLst.HasNotOptLst.Options_All,
                    //    pUcList_ItemListName = Lang.txtHasAgentCode
                    //});


                    //InitControl();

                }
                if (_spvm != null) {

                    _spvm.UcList1VM.PropertyChanged -= UcList1VM_PropertyChanged;
                    _spvm.UcList1VM.PropertyChanged += UcList1VM_PropertyChanged;

                    _spvm.UcList2VM.PropertyChanged -= UcList2VM_PropertyChanged;
                    _spvm.UcList2VM.PropertyChanged += UcList2VM_PropertyChanged;


                    _spvm.UcList3VM.PropertyChanged -= UcList3VM_PropertyChanged;
                    _spvm.UcList3VM.PropertyChanged += UcList3VM_PropertyChanged;

                    //  _spvm.UcList4VM.SelectedItem.Key = "";
                }
                return _spvm;
            }

        }

        private UcPagerViewModel _UcPagerVM;

        public UcPagerViewModel UcPagerVM {
            get {
                if (_UcPagerVM == null) {
                    _UcPagerVM = new UcPagerViewModel();
                    _UcPagerVM.PageSize = 20;
                    _UcPagerVM.PageNum = 1;
                    _UcPagerVM.PropertyChanged += _UcPagerVM_PropertyChanged;
                }
                return _UcPagerVM;
            }
        }

        private ObservableCollection<GetEAgentMDLstResult> _GetEAgentMDLstList;
        public ObservableCollection<GetEAgentMDLstResult> GetEAgentMDLstList {
            get {
                return _GetEAgentMDLstList;
            }
            set {
                Set(() => GetEAgentMDLstList, ref _GetEAgentMDLstList, value);
            }
        }

        private GetEAgentMDLstResult _SelectedGetEAgentMDLstList;
        public GetEAgentMDLstResult SelectedGetEAgentMDLstList {
            get {
                return _SelectedGetEAgentMDLstList;
            }
            set {
                Set(() => SelectedGetEAgentMDLstList, ref _SelectedGetEAgentMDLstList, value);
            }
        }

        public RelayCommand ShowNameColumnCommand { get; private set; }

        private bool __VisNameColumn = false;

        public bool VisNameColumn {
            get { return __VisNameColumn; }
            set { Set(() => VisNameColumn, ref __VisNameColumn, value); }
        }

        public RelayCommand ShowIDNoColumnCommand { get; private set; }

        private bool __VisIDNoColumn = false;

        public bool VisIDNoColumn {
            get { return __VisIDNoColumn; }
            set { Set(() => VisIDNoColumn, ref __VisIDNoColumn, value); }
        }

        public RelayCommand ShowBirthDayColumnCommand { get; private set; }

        private bool __VisBirthDayColumn = false;

        public bool VisBirthDayColumn {
            get { return __VisBirthDayColumn; }
            set { Set(() => VisBirthDayColumn, ref __VisBirthDayColumn, value); }
        }

        #endregion "getters and setters"

        #region "Command"
        private ICommand _EditGrid;
        public ICommand EditGrid {
            get {
                if (_EditGrid == null) {
                    _EditGrid = new RelayCommand<object>((param) => EditData(param));
                }
                return _EditGrid;
            }
        }
        #endregion "Command"

        #region "public function"
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.MDAGENTINFO;
            TitleName = Lang.typeMDAGENTINFO_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {
            Run_Base_Command(CommandLst.SearchCommand);
            base.Preload();
        }

        public override void Run_SearchCommand() {
            LoadData();

            base.Run_SearchCommand();
        }


        public override void Run_ResetCommand() {

            Run_Base_Command(CommandLst.SearchCommand);
            base.Run_ResetCommand();
        }

        //private RelayCommand __exportCommand;
        //public RelayCommand ExportCommand {
        //    get {
        //        if (__exportCommand == null)
        //            __exportCommand = new RelayCommand(OnExportCommand);
        //        return __exportCommand;
        //    }
        //}


        public override void Run_AddCommand() {
            CreatePage(typeof(MDAgentInfoDtlView).Module.Name, typeof(MDAgentInfoDtlView).FullName, ViewModelCode.OPERATETRANDTL, new ModelBase() { bActionType = ActionType.INSERT, bRowID = 0 }, ActionType.INSERT);
            base.Run_AddCommand();
        }

        public override void Run_DelCommand() {
            if (SelectedGetEAgentMDLstList == null) {
                ShowMessage(DialogType.Caution, Lang.global_msgInfoPlsChoose + Lang.wCurrCName_AgentSummary);
                return;
            }
            if (SelectedGetEAgentMDLstList.wStatus == 'C') {
                ShowMessage(DialogType.Caution, Lang.wCurrCName_AgentSummary + Lang.txtIsApproved);
                return;
            }

            SaveData();

            base.Run_DelCommand();
        }

        #endregion "public function"

        #region "private function"

        private void UcList1VM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "SelectedItem":
                    if (sender != null && _spvm.UcList1VM != null && _spvm.UcList1VM.SelectedItem != null) {
                        long _rowID = 0;
                        long.TryParse(_spvm.UcList1VM.SelectedItem.Key, out _rowID);
                        _spvm.UcList2VM.ItemList = LoadTeamOptionList(_rowID);
                    }
                    break;
                default:
                    break;
            }


        }

        private void UcList2VM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "SelectedItem":
                    if (sender != null && _spvm.UcList2VM != null && _spvm.UcList2VM.SelectedItem != null) {
                        long _rowID = 0;
                        long.TryParse(_spvm.UcList2VM.SelectedItem.Key, out _rowID);
                        _spvm.UcList3VM.ItemList = LoadTeamMemberOptionList(_rowID);

                    }
                    break;
                default:
                    break;
            }


        }
        private void UcList3VM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {

        }

        private async void LoadData() {
            try {
                IsBusy = true;
                long _pTeamRid = 0;
                if (_spvm.UcList2VM.SelectedItem != null)
                    _pTeamRid = string.IsNullOrEmpty(_spvm.UcList2VM.SelectedItem.Key) ? 0 : Convert.ToInt64(_spvm.UcList2VM.SelectedItem.Key);
                long _pUsrRid = 0;
                if (_spvm.UcList3VM.SelectedItem != null)
                    _pUsrRid = string.IsNullOrEmpty(_spvm.UcList3VM.SelectedItem.Key) ? 0 : Convert.ToInt64(_spvm.UcList3VM.SelectedItem.Key);

                GetEAgentMDLstRt _rt = new GetEAgentMDLstRt() {
                    pAgentCodeIn = _spvm.UcAgentCodeVM.wAgentCodeIn ?? "",
                    pAgentCName = _spvm.wText3,
                    //  pRefNo = _spvm.wText1,
                    pRefNo = "",
                    pTeamRid = _pTeamRid,
                    pUsrRid = _pUsrRid,
                    pIDNo = _spvm.wText2,
                    // pIsAgent = _spvm.UcList4VM.SelectedItem.Key
                    pIsAgent = ""


                };
                GetEAgentMDLstRp _rp = await _repository.GetEAgentMDLstAsync(_rt);
                if (_rp.msg == "OK") {
                    if (_rp.wRecordCount > 0) {
                        GetEAgentMDLstList = new ObservableCollection<GetEAgentMDLstResult>(_rp.wLst);
                        // UcPagerVM.RecordCount = _rp.wLst.Select(p => p.wCnt).FirstOrDefault() ?? 0;

                    } else {
                        if (GetEAgentMDLstList != null) {
                            GetEAgentMDLstList.Clear();
                        }
                        UcPagerVM.RecordCount = 0;
                    }

                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "/n" + _rp.msg);
                }


            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + "/n" + _ex.Message);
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

        private List<Option> LoadTeamOptionList(long pDeptId) {
            List<Option> _opLst = new List<Option>();
            try {
                GetTeamList_MarketingRt _rt = new GetTeamList_MarketingRt() { pLineGrp = LoginInfo.wLineGrp, pStatus = "A", pDeptRID = pDeptId };
                GetTeamList_MarketingRp _rp = _repository.GetTeamList_Marketing(_rt);
                if (_rp.msg == "OK") {
                    if (_rp.wRecordCount > 0) {
                        _opLst = (from o in _rp.wLst
                                  select new Option {
                                      Key = o.RowID.ToString(),
                                      Title = o.wName
                                  }).ToList();
                        _opLst.Insert(0, new Option() { Key = "", Title = Lang.All });
                    }

                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "/n" + _rp.msg);
                }

                return _opLst;
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + "/n" + _ex.Message);
                return _opLst;
            }
        }

        private List<Option> LoadTeamMemberOptionList(long teamRid) {
            List<Option> _opLst = new List<Option>();
            try {
                GetTeamMemberList_MarketingRt _rt = new GetTeamMemberList_MarketingRt() { pTeamRid = teamRid };
                GetTeamMemberList_MarketingRp _rp = _repository.GetTeamMemberList_Marketing(_rt);
                if (_rp.msg == "OK") {
                    if (_rp.wRecordCount > 0) {
                        _opLst = (from o in _rp.wLst
                                  select new Option {
                                      Key = o.wUsrRID.ToString(),
                                      Title = o.wCName
                                  }).ToList();
                        _opLst.Insert(0, new Option() { Key = "", Title = Lang.All });
                    }

                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "/n" + _rp.msg);
                }
                return _opLst;

            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + "/n" + _ex.Message);
                return _opLst;

            }

        }

        private void EditData(object pRecord) {
            //if (pRecord != null && pRecord is GetEAgentMDLstResult) {
            //    GetEAgentMDLstResult _model = (GetEAgentMDLstResult)pRecord;
            //    CreatePage(typeof(MDAgentInfoDtlView).Module.Name, typeof(MDAgentInfoDtlView).FullName, ViewModelCode.MDAGENTINFODTL, new ModelBase() { bRowID = _model.RowID, bData = _model, bActionType = ActionType.UPDATE }, ActionType.EDIT);
            //}

            ActionType _at = ActionType.EDIT;

            SearchStr = "";
            GetEAgentMDLstResult _model = (GetEAgentMDLstResult)pRecord;
            SearchStr = _model.RowID.ToString();

            //Check_ActionCodeProcess(_at.ToString(), new ModelBase() { bData = pRecord, bActionType = _at });

            //GetEAgentMDLstResult _model = (GetEAgentMDLstResult)pRecord;
            SearchStr = "";
            MDAgentInfoModel _mdAgentInfoModel = new MDAgentInfoModel {
                AgentCodeIn = _model.wAgentCodeIn,
                AgentCode_Display = _model.wAgentCode_Display,
                AgentCName = _model.wCName
            };

            CreatePopup(typeof(Marketing.View.PopUp.PopUpMDAgentInfoDtlCefView), "PopUpMDAgentInfoDtlCefView", new ModelBase() { bData = _mdAgentInfoModel }, true, ActionType.NONE, true, false);

        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {

            if ((GetEAgentMDLstResult)pParam.bData != null) {
                GetEAgentMDLstResult _model = (GetEAgentMDLstResult)pParam.bData;
                SearchStr = "";
                MDAgentInfoModel _mdAgentInfoModel = new MDAgentInfoModel {
                    AgentCodeIn = _model.wAgentCodeIn,
                    AgentCode_Display = _model.wAgentCode_Display,
                    AgentCName = _model.wCName
                };

                CreatePopup(typeof(Marketing.View.PopUp.PopUpMDAgentInfoDtlCefView), "PopUpMDAgentInfoDtlCefView", new ModelBase() { bData = _mdAgentInfoModel }, true, ActionType.NONE, true, false);
                //CreatePage(typeof(MDAgentInfoDtlView).Module.Name, typeof(MDAgentInfoDtlView).FullName, ViewModelCode.MDAGENTINFODTL, new ModelBase() { bRowID = _model.RowID, bData = _model, bActionType = ActionType.UPDATE }, ActionType.EDIT);
            }
            if (pActionType == "SEARCH_SECRET" && pFunctionCd == ViewModelCode.MDAGENTINFO) {
                if (pParam.bType == "ShowNameColumn") VisNameColumn = true;
                if (pParam.bType == "ShowIDNoColumn") VisIDNoColumn = true;
                if (pParam.bType == "ShowBirthDayColumn") VisBirthDayColumn = true;
            }
        }


        private async void LogUserEnquiry() {
            await SetUserEnquiryLog(UserEnquiryType.AGENT, "EDIT");
        }

        public override bool Before_ExportCommand() {
            SearchStr = "";
            SearchStr = SelectedGetEAgentMDLstList.RowID.ToString();
            return base.Before_ExportCommand();
        }

        public override void Run_ExportCommand() {
            if (SelectedGetEAgentMDLstList == null) {
                ShowMessage(DialogType.Caution, Lang.global_msgInfoPlsChoose + Lang.wCurrCName_AgentSummary);
                return;
            }
            ExcelReport();
            base.Run_ExportCommand();
        }

        private void ExcelReport() {
            string strExtend = string.Format("pReport={0}&pRefNo={1}&pIsPDF={2}&pUsrID={3}",
                                             "MDAGENTINFO", SelectedGetEAgentMDLstList.wRefNo, "N", LoginInfo.wUserId);

            Call_ExcelExport(strExtend, base.FunctionCd);

        }



        private async void Call_ExcelExport(string pParam, string pFunctionCd = null, int filterRowNumber = 0) {
            IsBusy = true;
            try {
                GenAccessTokenRp _rp = await _repository.GenAccessToken(pParam);
                if (_rp == null) return;
                if (_rp.msg == ConstantString.STR_OK) {
                    GetExcelExportRp _grp = await _repository.GetExcelExport(_rp.bToken);
                    if (_grp.msg == "OK") {
                        if (_grp.pData == null || _grp.pData.Length == 0)
                            throw new CustomException(Lang.global_msgNoRecord);
                        Open_Files(_grp.pData, pFunctionCd, ExportFileType.EXCEL, 0);
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _grp.msg + _grp.msgInfo);
                    }

                } else {
                }
            } catch (CustomException _ce) {
                ShowMessage(_ce.dialogType, _ce.Message);
            } catch (Exception ex) {
                throw ex;
            } finally {
                IsBusy = false;
            }
        }

        public override bool Before_PrintCommand() {
            SearchStr = "";
            SearchStr = SelectedGetEAgentMDLstList.RowID.ToString();
            return base.Before_PrintCommand();
        }

        public override void Run_PrintCommand() {
            string strExtend = string.Format("pReport={0}&pRefNo={1}&pIsPDF={2}&pUsrID={3}",
                                             "MDAGENTINFO", SelectedGetEAgentMDLstList.wRefNo, "Y", UpdateUserRid);
            Call_ActiveReport(strExtend, base.FunctionCd, Lang.RptMDAGENTINFODTL);
            base.Run_PrintCommand();
        }



        private async void Call_ActiveReport(string pParam, string pFunctionCd = null, string pReportName = "", int filterRowNumber = 0) {
            GetActiveRptRp _grp = new GetActiveRptRp();
            string _taskKey = Variable.Get_IncrementTaskKey("Report");
            bool _isNoData = false;
            IsBusy = true;

            try {
                GenAccessTokenRp _rp = await _repository.GenAccessToken(pParam);
                if (_rp == null) return;
                if (_rp.msg == ConstantString.STR_OK) {
                    SetTaskInProgress(true, "Pdf", _taskKey, pReportName, true, null, "", "", null);
                    _grp = await _repository.GetActiveReport(_rp.bToken);
                    if (_grp.msg == "OK") {
                        if (_grp.pData == null || _grp.pData.Length == 0) {
                            _isNoData = true;
                            throw new CustomException(Lang.global_msgNoRecord);
                        }
                        Open_Files(_grp.pData, pFunctionCd, ExportFileType.PDF, 0);
                    } else {
                        _isNoData = true;
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _grp.msg + _grp.msgInfo);
                    }
                } else {
                    //AppMessages.StatusMessage.Send(new StatusChangeMessage() { Message = _rp.msg });
                }
            } catch (CustomException _ce) {
                ShowMessage(_ce.dialogType, _ce.Message);
            } catch (Exception ex) {
                throw ex;
            } finally {
                IsBusy = false;
                bool _isShowMsg = (_isNoData) ? false : true;
                bool _isRemoveProgress = (_isNoData) ? true : false;
                SetTaskInProgress(false, "Pdf", _taskKey, pReportName, true, new ModelBase() { bData = _grp.pData, bFunctionCd = pFunctionCd, bActionType = ActionType.PRINT }, "RollsMary.Report.dll", "RollsMary.Report.View.ReportOperationView", null, _isRemoveProgress, _isShowMsg);
            }
        }

        private async void SaveData() {
            IsBusy = true;
            try {

                List<eAgentMDModel> _MDLst = new List<eAgentMDModel>();

                //MD INFO

                eAgentMDModel _md = new eAgentMDModel();

                _md = SelectedGetEAgentMDLstList.CastWithPropertyNames<eAgentMDModel>();
                _md.RecordState = "D";
                _md.wUpdBy = UpdateUserRid ?? 0;
                _md.wUpdDt = DateTime.Now;

                _MDLst.Add(_md);

                SetProcessEAgentMDRt _rt = new SetProcessEAgentMDRt() {
                    pMDData = _MDLst.ToArray(),
                    pMDInfoData = new List<GetEAgentMDInfoResult>().ToArray(),
                    pCompData = new List<GetEAgentMDCompInfoResult>().ToArray(),
                    pOtherData = new List<GetEAgentMDOtherInfoResult>().ToArray(),
                    pTelData = new List<GetAgentMDTelResult>().ToArray(),
                    pUpdBy = UpdateUserRid ?? 0,
                    bActionType = 'D',
                    bMainCompNo = LoginInfo.wCompNo
                };

                SetProcessEAgentMDRp _rp = await _repository.SetProcessEAgentMDAsync(_rt);
                if (_rp != null) {
                    if (_rp.msg == "OK") {
                        ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                        this.Run_SearchCommand();
                    } else {
                        ShowMessage(DialogType.Information, _rp.msg);
                    }

                }

            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _ex.Message);
            } finally {
                IsBusy = false;
            }
        }


        private void OnShowNameColumnCommand() {

            if (!VisNameColumn) {
                AuthorizedModel _Authorized = __Authorized;
                __Authorized = null;

                SearchStr = "客戶背景資料報告管理 - 戶口名字";
                Check_ActionCodeProcess("SEARCH_SECRET", new ModelBase { bFunctionCd = ViewModelCode.MDAGENTINFO, bType = "ShowNameColumn" }, ViewModelCode.MDAGENTINFO, _Authorized);

                SearchStr = "";

            }
        }

        private void OnShowIDNoColumnCommand() {

            if (!VisIDNoColumn) {
                AuthorizedModel _Authorized = __Authorized;
                __Authorized = null;

                SearchStr = "客戶背景資料報告管理 - 證件號碼";
                Check_ActionCodeProcess("SEARCH_SECRET", new ModelBase { bFunctionCd = ViewModelCode.MDAGENTINFO, bType = "ShowIDNoColumn" }, ViewModelCode.MDAGENTINFO, _Authorized);

                SearchStr = "";

            }
        }

        private void OnShowBirthDayColumnCommand() {

            if (!VisBirthDayColumn) {
                AuthorizedModel _Authorized = __Authorized;
                __Authorized = null;

                SearchStr = "客戶背景資料報告管理 - 出生日期";
                Check_ActionCodeProcess("SEARCH_SECRET", new ModelBase { bFunctionCd = ViewModelCode.MDAGENTINFO, bType = "ShowBirthDayColumn" }, ViewModelCode.MDAGENTINFO, _Authorized);

                SearchStr = "";

            }


        }


        #endregion "private function"


    }


}
