using GalaSoft.MvvmLight.Command;
using RollsMary.Agent.AgentService;
using RollsMary.Agent.Model;
using RollsMary.Agent.Service;
using RollsMary.Agent.View;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.IO;
using System.Linq;
using System.Windows.Input;
using System.Windows.Media.Imaging;

namespace RollsMary.Agent.ViewModel {
    /// <summary>
    /// 戶口資料 > 戶口備註管理
    /// </summary>
    public class AgentRemarkHisLstViewModel : RollsMary.Base.ViewModel.ViewModelBase {


        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (_UcPagerVM != null) {
                _UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
                _UcPagerVM.Cleanup();
            }
            _spvm.Cleanup();
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<AgentRemarkHisLstViewModel>(TypeKey);
        }

        #region private properties
        private AgentRepository _repository = new AgentRepository();
        #endregion

        public AgentRemarkHisLstViewModel() {

        }
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.AGENTREMARKHISLST;
            ModuleTitle = Lang.txtAgentRemarkHisLst;
            TitleName = Lang.txtAgentRemarkHisLst;

            base.Set_ViewModel();
        }

        private ObservableCollection<GetAgentRemarkHisResult> _agentRemarkResult;
        public ObservableCollection<GetAgentRemarkHisResult> AgentRemarkResult {
            get { return _agentRemarkResult; }
            set { Set(() => AgentRemarkResult, ref _agentRemarkResult, value); }
        }



        //Search Panel Binding
        private SearchPanelViewModel _spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (_spvm == null) {
                    _spvm = new SearchPanelViewModel(this.FunctionCd);
                    _spvm.SearchPanelModel = new List<Base.Model.SearchPanelModel>();
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.AgentCode, pSeq = 1, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.UcList1, pSeq = 2, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pUcList_ItemList = DepartmentLst.OptionsAll, pUcList_ItemListName = Lang.wCrtDept, pUcList_ShowType = UcListShowType.ComboBox });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.UcList2, pSeq = 3, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pUcList_ItemList = CompanyLst.OptionsAll, pUcList_ItemListName = Lang.wCrtCompNo, pUcList_ShowType = UcListShowType.ComboBox });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.UcList3, pSeq = 4, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pUcList_ItemList = DepartmentLst.OptionsAll, pUcList_ItemListName = Lang.txtReadDept, pUcList_ShowType = UcListShowType.ComboBox });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.UcList4, pSeq = 5, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pUcList_ItemList = CompanyLst.OptionsAll, pUcList_ItemListName = Lang.wForCompNo, pUcList_ShowType = UcListShowType.ComboBox });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.UcList5, pSeq = 6, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pUcList_ItemList = ImportanceLst.Options, pUcList_ItemListName = Lang.wImportance, pUcList_ShowType = UcListShowType.ListBox });

                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.UcList6, pSeq = 7, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pUcList_ItemList = RemarkForFuncOptLst.OptionsAll, pUcList_ItemListName = Lang.global_txtRemarkForFunc, pUcList_ShowType = UcListShowType.ComboBox });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Date, pSeq = 8, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pDate_DateText = Lang.wEffectYearMth, pDateIsShowYear = false, pDateIsShowYearMth = false, pDateIsShowDate = true });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.DateTimePeriod, pSeq = 9, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pDatePeriod_txtDatePeriod = Lang.txtUpdt });

                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Text1, pSeq = 10, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pText_Text = Lang.wCrtBy });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Text2, pSeq = 11, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pText_Text = Lang.wUpdByLastCName });

                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.CheckBox1, pSeq = 12, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pCheckBox_Text = Lang.statusActive });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.CheckBox2, pSeq = 13, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pCheckBox_Text = Lang.statusInactive });


                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.UcList7, pSeq = 14, pVisibility = true, pParentPanel = ParentPanel.NormalPanel,
                        pUcList_ItemList = Share.Global.OptionLst.AgentStatusLst.OptionsAll, pUcList_ItemListName = Lang.txtAccountStatus
                    });

                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Text3, pSeq = 15, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pText_Text = Lang.txtKeywordSearch });

                    _spvm.UcDateTimePeriodVM.IsShowDateShift = _spvm.UcDateTimePeriodVM.IsShowTime = false;
                    _spvm.UcDateTimePeriodVM.wFmDate = _spvm.UcDateTimePeriodVM.wToDate = null;
                    SetInitSearchPanel();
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

        //Command Function
        public override void Run_AddCommand() {
            ModelBase _param = new EditAgentRemarkHisMessage() { RowId = -1, bActionType = ActionType.INSERT, pActionType = 'I' };
            CreatePageAgentRemarkHisDtl(_param);
            base.Run_AddCommand();
        }
        public override void Run_ResetCommand() {
            if (_spvm != null) {
                _spvm.Reset();
                SetInitSearchPanel();
            }
            Run_Base_Command(CommandLst.SearchCommand);
            base.Run_ResetCommand();
        }

        public override bool Before_SearchCommand() {
            SearchStr = _spvm.GetSearchStr();
            __PageAgentCodeIn = _spvm.UcAgentCodeVM.wAgentCodeIn;

            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            //LoadData();
            SearchStr_Org = _spvm.GetSearchStr();
            _UcPagerVM.PageNum = 1;
            base.Run_SearchCommand();
        }

        public override void Preload() {

            if (ParamIn != null) {
                if (ParamIn is ModelBase) {
                    _spvm.UcAgentCodeVM.wAgentCodeIn = (ParamIn as ModelBase).bAgentCodeIn;
                }
            }
            //Run_Base_Command(CommandLst.SearchCommand);
            PreloadData();
            base.Preload();
        }

        //public override void Run_ListViewExportCommand(object pListView) {
        //    base.Base_ListViewExport<GetAgentRemarkHisResult>(pListView);
        //}

        //Grid Command
        private ICommand _editGrid;
        public ICommand editGrid {
            get {
                if (_editGrid == null) {
                    _editGrid = new RelayCommand<object>((param) => EditData(param));
                }
                return _editGrid;
            }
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
                            throw new Share.Helper.CustomException(Lang.global_msgNoRecord);
                        Open_Files(_grp.pData, pFunctionCd, ExportFileType.EXCEL, 0);
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _grp.msg);
                    }
                } else {
                    //AppMessages.StatusMessage.Send(new StatusChangeMessage() { Message = _rp.msg });
                }
            } catch (Share.Helper.CustomException _ce) {
                ShowMessage(_ce.dialogType, _ce.Message);
            } catch (Exception ex) {
                throw ex;
            } finally {
                IsBusy = false;
            }
        }
        private async void OnExportExcel() {

            GetAgentRemarkHisLstRt AgentRemarkHisLstRt = new GetAgentRemarkHisLstRt();
            AgentRemarkHisLstRt.pAgentCodeIn = _spvm.UcAgentCodeVM.wAgentCodeIn;

            AgentRemarkHisLstRt.pCrtDept = _spvm.UcList1VM.SelectedItem == null ? String.Empty : _spvm.UcList1VM.SelectedItem.Key;
            AgentRemarkHisLstRt.pCompNo = _spvm.UcList2VM.SelectedItem == null ? 0 : Convert.ToInt32(_spvm.UcList2VM.SelectedItem.Key);
            AgentRemarkHisLstRt.pLocation = _spvm.UcList3VM.SelectedItem == null ? String.Empty : _spvm.UcList3VM.SelectedItem.Key;
            if (_spvm.UcList4VM.SelectedItem != null && _spvm.UcList4VM.SelectedItem.Key != "0") {
                AgentRemarkHisLstRt.pForCompNo = Convert.ToInt32(_spvm.UcList4VM.SelectedItem.Key);
            } else {
                AgentRemarkHisLstRt.pForCompNo = null;
            }
            if (_spvm.UcList5VM.SelectedItem != null && _spvm.UcList5VM.SelectedItem.Key != "0") {
                AgentRemarkHisLstRt.pImportance = Convert.ToInt32(_spvm.UcList5VM.SelectedItem.Key);
            } else {
                AgentRemarkHisLstRt.pImportance = null;
            }

            AgentRemarkHisLstRt.pExpireDatetime = _spvm.UcDateVM.wDate;
            AgentRemarkHisLstRt.pLineGrp = LoginInfo.wLineGrp;
            AgentRemarkHisLstRt.pForFunc = _spvm.UcList6VM.SelectedItem.Key;
            AgentRemarkHisLstRt.pKeyWords = _spvm.wText3;

            AgentRemarkHisLstRt.bPageNum = _UcPagerVM.PageNum;
            AgentRemarkHisLstRt.bPageSize = _UcPagerVM.PageSize;
            AgentRemarkHisLstRt.bSort = _UcPagerVM.SortParam;



            AgentRemarkHisLstRt.pFUpdDt = (_spvm.UcDateTimePeriodVM != null) ? _spvm.UcDateTimePeriodVM.wFmDate : null; ;
            AgentRemarkHisLstRt.pTUpdDt = (_spvm.UcDateTimePeriodVM != null) ? _spvm.UcDateTimePeriodVM.wToDate : null; ;
            AgentRemarkHisLstRt.pUpdByCName = _spvm.wText2;

            AgentRemarkHisLstRt.pStatus = "B";
            if ((_spvm.wCheckBox1 ?? "N").Equals("Y") && (_spvm.wCheckBox2 ?? "N").Equals("N"))
                AgentRemarkHisLstRt.pStatus = "A";
            else if ((_spvm.wCheckBox1 ?? "N").Equals("N") && (_spvm.wCheckBox2 ?? "N").Equals("Y"))
                AgentRemarkHisLstRt.pStatus = "T";

            AgentRemarkHisLstRt.pAgentStatus = _spvm.UcList7VM.SelectedItem.Key;
            GetAgentRemarkHisLstRp _rp = await _repository.GetAgentRemarkHisLst(AgentRemarkHisLstRt);
            if (_rp.msg == "OK") {
                if (_rp.mLst.Any()) {
                    AgentRemarkHisLstRt.bPageNum = 1;
                    AgentRemarkHisLstRt.bPageSize = _rp.mLst.Select(s => s.wCnt).FirstOrDefault() ?? 0;
                }
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
            }

            String strExtend = string.Format("pReport={0}&pLineGrp={1}&pAgentCodeIn={2}&pLocation={3}&pForCompNo={4}&pCrtDept={5}&pCompNo={6}&pImportance={7}&pExpireDatetime={8}&pFUpdDt={9}" +
                                             "&pTUpdDt={10}&pCrtByCName={11}&pUpdByCName={12}&pForFunc={13}&pStatus={14}&pAgentStatus={15}&pKeyWords={16}&pSort={17}&pPageNum={18}&pPageSize={19}"
                                              , "AGENTREMARKHIS", AgentRemarkHisLstRt.pLineGrp, AgentRemarkHisLstRt.pAgentCodeIn, AgentRemarkHisLstRt.pLocation, AgentRemarkHisLstRt.pForCompNo,
                                               AgentRemarkHisLstRt.pCrtDept, AgentRemarkHisLstRt.pCompNo, AgentRemarkHisLstRt.pImportance,
                                               Utils.DateTimeToString(AgentRemarkHisLstRt.pExpireDatetime, ConstantString.STR_DATETIME),
                                               Utils.DateTimeToString(AgentRemarkHisLstRt.pFUpdDt, ConstantString.STR_DATETIME),
                                               Utils.DateTimeToString(AgentRemarkHisLstRt.pTUpdDt, ConstantString.STR_DATETIME),
                                               AgentRemarkHisLstRt.pCrtByCName, AgentRemarkHisLstRt.pUpdByCName, AgentRemarkHisLstRt.pForFunc, AgentRemarkHisLstRt.pStatus,
                                               AgentRemarkHisLstRt.pAgentStatus, AgentRemarkHisLstRt.pKeyWords, AgentRemarkHisLstRt.bSort, AgentRemarkHisLstRt.bPageNum, AgentRemarkHisLstRt.bPageSize);
            Call_ExcelExport(strExtend, base.FunctionCd);
        }

        public override void Run_ExportCommand() {

            if (_spvm.UcDateVM.wYearMth != null) {
                OnExportExcel();
                base.Run_ExportCommand();


            } else {
                ShowMessage(DialogType.Warning, Lang.txtMDWinLossReportWarningMsg);
            }

        }

        #region Function
        private async void LoadData() {
            try {
                IsBusy = true;
                GetAgentRemarkHisLstRt _rt = new GetAgentRemarkHisLstRt();

                _rt.pAgentCodeIn = _spvm.UcAgentCodeVM.wAgentCodeIn;

                _rt.pCrtDept = _spvm.UcList1VM.SelectedItem == null ? String.Empty : _spvm.UcList1VM.SelectedItem.Key;
                _rt.pCompNo = _spvm.UcList2VM.SelectedItem == null ? 0 : Convert.ToInt32(_spvm.UcList2VM.SelectedItem.Key);
                _rt.pLocation = _spvm.UcList3VM.SelectedItem == null ? String.Empty : _spvm.UcList3VM.SelectedItem.Key;
                if (_spvm.UcList4VM.SelectedItem != null && _spvm.UcList4VM.SelectedItem.Key != "0") {
                    _rt.pForCompNo = Convert.ToInt32(_spvm.UcList4VM.SelectedItem.Key);
                } else {
                    _rt.pForCompNo = null;
                }
                if (_spvm.UcList5VM.SelectedItem != null && _spvm.UcList5VM.SelectedItem.Key != "0") {
                    _rt.pImportance = Convert.ToInt32(_spvm.UcList5VM.SelectedItem.Key);
                } else {
                    _rt.pImportance = null;
                }

                _rt.pExpireDatetime = _spvm.UcDateVM.wDate;
                _rt.pCrtByCName = _spvm.wText1;
                _rt.pLineGrp = LoginInfo.wLineGrp;
                _rt.pForFunc = _spvm.UcList6VM.SelectedItem.Key;
                _rt.pKeyWords = _spvm.wText3;

                _rt.bPageNum = _UcPagerVM.PageNum;
                _rt.bPageSize = _UcPagerVM.PageSize;
                _rt.bSort = _UcPagerVM.SortParam;

                _rt.pFUpdDt = (_spvm.UcDateTimePeriodVM != null) ? _spvm.UcDateTimePeriodVM.wFmDate : null; ;
                _rt.pTUpdDt = (_spvm.UcDateTimePeriodVM != null) ? _spvm.UcDateTimePeriodVM.wToDate : null; ;
                _rt.pUpdByCName = _spvm.wText2;

                _rt.pStatus = "B";
                if ((_spvm.wCheckBox1 ?? "N").Equals("Y") && (_spvm.wCheckBox2 ?? "N").Equals("N"))
                    _rt.pStatus = "A";
                else if ((_spvm.wCheckBox1 ?? "N").Equals("N") && (_spvm.wCheckBox2 ?? "N").Equals("Y"))
                    _rt.pStatus = "T";

                _rt.pAgentStatus = _spvm.UcList7VM.SelectedItem.Key;
                GetAgentRemarkHisLstRp _rp = await _repository.GetAgentRemarkHisLst(_rt);
                if (_rp.msg == "OK") {
                    if (_rp.mLst.Any()) {
                        AgentRemarkResult = new ObservableCollection<GetAgentRemarkHisResult>(_rp.mLst);
                        _UcPagerVM.RecordCount = AgentRemarkResult.Select(s => s.wCnt).FirstOrDefault() ?? 0;
                        if (_spvm != null) {
                            _spvm.ShowShortSearchPanel();
                        }
                    } else {
                        _UcPagerVM.RecordCount = 0;
                        if (AgentRemarkResult != null)
                            AgentRemarkResult.Clear();

                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                }
            } finally {
                IsBusy = false;
            }
        }

        private void EditData(object pRecord) {
            Check_ActionCodeProcess("EDIT", new EditAgentRemarkHisMessage() { RowId = ((GetAgentRemarkHisResult)pRecord).RowID, pActionType = 'U', bActionType = ActionType.EDIT });
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            // Core View
            if (pActionType == "SEARCH") {
                LoadData();
            } else {
                CreatePageAgentRemarkHisDtl(pParam);
            }
        }

        private void CreatePageAgentRemarkHisDtl(ModelBase pParam) {

            CreatePage(typeof(AgentRemarkHisDtlView).Module.Name, typeof(AgentRemarkHisDtlView).FullName, "AGENTREMARKHISDTL", pParam, pParam.bActionType);
            //CreatePopup(typeof(AgentRemarkHisDtlView), typeof(AgentRemarkHisDtlView).FullName,
            //            new ModelBase() {bFunctionCd = "AGENTREMARKHISDTL", bActionType = pParam.bActionType, bRowID = pParam.bRowID });
        }

        private void PreloadData() {
            SearchStr_Org = _spvm.GetSearchStr();
            Check_ActionCodeProcess("SEARCH", new EditAgentRemarkHisMessage() { bActionType = ActionType.SEARCH });
        }

        void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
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

        private void SetInitSearchPanel() {
            //_spvm.UcList2VM.SelectedItem = _spvm.UcList2VM.ItemList.Where(x => x.Key == LoginInfo.wCompNo.ToString()).FirstOrDefault();
            //_spvm.UcList4VM.SelectedItem = _spvm.UcList4VM.ItemList.Where(x => x.Key == LoginInfo.wCompNo.ToString()).FirstOrDefault();
            _spvm.UcList5VM.SelectedItem = null;
            _spvm.UcList7VM.SelectedItem = _spvm.UcList7VM.ItemList.Where(x => x.Key == "A").FirstOrDefault();
        }
        #endregion

        #region Resize Images
        private string __mydocpath = Environment.CurrentDirectory + "\\logs";

        private RelayCommand __ResizeImageCommand;

        public RelayCommand ResizeImageCommand {
            get {
                if (__ResizeImageCommand == null) {
                    __ResizeImageCommand = new RelayCommand(() => this.OnResizeImageCommand());
                }
                return __ResizeImageCommand;
            }
        }

        private List<string> _finishedImgID = new List<string>();
        private async void OnResizeImageCommand() {
            try {
                IsBusy = true;

                GetLargeSizeImagesRp _rp = await _repository.GetLargeSizeImages();
                Base.BaseService.GetDocumentByCategoryTypeRp rp = new Base.BaseService.GetDocumentByCategoryTypeRp();
                var _bRepository = new Base.Service.BaseRepository();
                if (_rp.msg == "OK") {
                    if (_rp.wLst.Any()) {
                        foreach (var _img in _rp.wLst) {
                            rp = await _bRepository.GetDocumentByCategoryTypeAsync(
                                new Base.BaseService.GetDocumentByCategoryTypeRt() {
                                    pRefRID = _img.wRefRID, pCategory = _img.wCategory, pType = _img.wType
                                });
                            SaveFile(_img, rp.wByteFileLst[0]);
                            RemoveFile(_img);
                            rp = null;
                        }
                    } else {
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                }
            } catch (Exception _ex) {

            } finally {
                var _filename = @"\ResizeImageLog_" + DateTime.Now.AddHours(8).Ticks + ".txt";

                using (StreamWriter outputFile = new StreamWriter(__mydocpath + _filename, true)) {
                    foreach (var _rowId in _finishedImgID) {
                        outputFile.WriteLine("'" + _rowId + "', ");
                    }
                }
                _finishedImgID = new List<string>();
                IsBusy = false;
            }
        }

        private byte[] ResizeImage(byte[] imageByte) {

            var _image = new BitmapImage();
            using (var _ms = new MemoryStream(imageByte)) {
                _image.BeginInit();
                _image.CacheOption = BitmapCacheOption.OnLoad; // here
                _image.StreamSource = _ms;
                _image.EndInit();
            }
            imageByte = null;

            int _longSide = Math.Max(_image.PixelHeight, _image.PixelWidth);
            double _ratio = (_longSide >= ConstantString.IMAGERESOLUTION) ? (ConstantString.IMAGERESOLUTION / _longSide) : 1;
            _image.DecodePixelHeight = (int)(_image.PixelHeight * _ratio);
            _image.DecodePixelWidth = (int)(_image.PixelWidth * _ratio);
            //wPhoto.EndInit();

            JpegBitmapEncoder encoder = new JpegBitmapEncoder();
            encoder.Frames.Add(BitmapFrame.Create(_image));
            using (MemoryStream ms = new MemoryStream()) {
                encoder.Save(ms);
                return ms.ToArray();
            }
        }

        private async void SaveFile(GetLargeSizeImagesResult toResize, byte[] imgToResize) {
            List<GetDocumentResult> photoLst = new List<GetDocumentResult>();
            photoLst.Add(new GetDocumentResult() {
                RowID = 0,
                wCageCodeIn = toResize.wCageCodeIn,
                wCompNo = toResize.wCompNo,
                wRefTable = toResize.wRefTable,
                wRefRID = Convert.ToInt64(toResize.wRefRID),
                wStatus = toResize.wStatus,
                wType = toResize.wType,
                wUpdDt = toResize.wUpdDt,
                wCategory = toResize.wCategory,
                wDesc = toResize.wDesc,
                wDocExt = toResize.wDocExt,
                wDocName = toResize.wDocName,
                wUpdBy = toResize.wUpdBy,
                wSysRemark = toResize.wSysRemark
            });
            SetDocument_AgentRp _rtn = new SetDocument_AgentRp();
            SetDocument_AgentRt rt = new SetDocument_AgentRt() {
                //bActionType = PageActionType == ActionType.INSERT ? 'I' : PageActionType == ActionType.EDIT ? 'U' : 'D',
                bActionType = 'I',
                pDocumentModel = photoLst.ToArray(),
                pByteFile = ResizeImage(imgToResize),
                bMainCompNo = LoginInfo.wCompMainNo
            };
            /* Add to list before start async task to make sure the ID can write to file */
            _finishedImgID.Add(toResize.RowID.ToString());
            _rtn = await _repository.SetDocumentAsync(rt);
            if (_rtn.ErrCode == 0) {
                ShowMessage(DialogType.Information, toResize.RowID.ToString() + "\n" + Lang.global_msgSuccess);
            } else {
                /* remove if the async task is fail */
                _finishedImgID.Remove(toResize.RowID.ToString());
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rtn.msg);
            }
            rt = null;
        }

        private async void RemoveFile(GetLargeSizeImagesResult toRemove) {
            SetDocument_AgentRp _rtn = new SetDocument_AgentRp();

            _rtn = await _repository.SetDocumentAsync(new SetDocument_AgentRt() {
                pDocumentModel = new GetDocumentResult[] { new GetDocumentResult() { RowID = toRemove.RowID, wStatus = toRemove.wStatus } },
                bActionType = 'D',
                bMainCompNo = LoginInfo.wCompMainNo
            });
            if (_rtn.ErrCode == 0) {
                //ShowMessage(DialogType.Information, Lang.global_msgSuccess);
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rtn.msg);
            }
        }
        #endregion

    }
}
