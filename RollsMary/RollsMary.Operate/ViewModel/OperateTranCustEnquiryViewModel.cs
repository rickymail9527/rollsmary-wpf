using AcsFabric.Data.Helper;
using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Operate.OperateDbService;
using RollsMary.Operate.Service;
using RollsMary.Operate.View;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using RollsMary.Share.Models.Operate;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows;
using System.Windows.Input;
using System.Xml.Linq;

namespace RollsMary.Operate.ViewModel {
    /// <summary>
    /// 營運客人
    /// </summary>
    public class OperateTranCustEnquiryViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<OperateTranCustEnquiryViewModel>(TypeKey);
        }

        #region private properties
        private OperateDbRepository __repositoryDb;
        #endregion

        #region Constructor
        public OperateTranCustEnquiryViewModel() {
            __repositoryDb = new OperateDbRepository();
        }
        #endregion

        #region override

        public override void Set_ViewModel() {

            FunctionCd = ViewModelCode.OPERATETRANCUSTENQUIRY;
            ModuleTitle = Lang.typeOperateTranCustEnquiry_Core;
            SetDtlTitleName(Lang.typeOperateTranCustEnquiry_Core);

            base.Set_ViewModel();
        }

        //public override void Preload() {
        //    Run_Base_Command(CommandLst.SearchCommand);
        //    base.Preload();

        //}

        public override void Run_ResetCommand() {
            InitControl();
            // Run_Base_Command(CommandLst.SearchCommand);
            base.Run_ResetCommand();
        }

        //public override void Run_AddCommand() {
        //    ModelBase _param = new ModelBase() { bRowID = -1, bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.OPERATETRANDTL };
        //    CreatePage(typeof(OperateTranCustEnquiryView).Module.Name, typeof(OperateTranCustEnquiryView).FullName, ViewModelCode.OPERATETRANDTL, new ModelBase() { bRowID = -1 }, ActionType.INSERT);
        //    base.Run_AddCommand();
        //}

        public override bool Before_SearchCommand() {
            SearchStr = _spvm.GetSearchStr();
            string _fileName = _spvm.UcPhotoUploadVM.wFilePath;
            if (string.IsNullOrEmpty(_fileName) && string.IsNullOrEmpty(_spvm.wText1.Trim())) {
                ShowMessage(DialogType.Information, Lang.global_msgInfMOneEntryAtLeastRequired);
                InitControl();
                return false;
            }


            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            IsRunSearchCommand = true;
            UcPagerVM.PageNum = 1;
            base.Run_SearchCommand();
        }

        //public override void Run_SMSCommand() {
        //    OpenSmsDemo();
        //    base.Run_SMSCommand();
        //}


        public override void Run_ExportCommand() {
            if (OperateTranLst.Count > 0) {
                OnExportData();
                base.Run_ExportCommand();
            }
        }
        #endregion

        #region getter and setter
        private SearchPanelViewModel _spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (_spvm == null) {
                    _spvm = new SearchPanelViewModel(this.FunctionCd);
                    _spvm.SearchPanelModel = new List<Base.Model.SearchPanelModel>();

                    //交易編號
                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.Text1,
                        pSeq = 1,
                        pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel,
                        pText_Text = Lang.wTranNo
                    });

                    //瀏覽
                    _spvm.SearchPanelModel.Add(new SearchPanelModel() {
                        pControl = SearchControl.UcPhotoUpload,
                        pVisibility = true,
                        pSeq = 2,
                        pUcPhotoUploadVM_Title = Lang.txtCustomerPhoto,
                        pParentPanel = ParentPanel.NormalPanel

                    });



                    //  InitControl();
                }
                return _spvm;
            }
        }

        private ObservableCollection<GetOperateTranDtl_ByCustomerListResult> _OperateTranLst;
        public ObservableCollection<GetOperateTranDtl_ByCustomerListResult> OperateTranLst {
            get { return _OperateTranLst; }
            set { Set(() => OperateTranLst, ref _OperateTranLst, value); }
        }

        private GetOperateTranDtl_ByCustomerListResult _OperateTranSltItem;
        public GetOperateTranDtl_ByCustomerListResult OperateTranSltItem {
            get { return _OperateTranSltItem; }
            set {
                Set(() => OperateTranSltItem, ref _OperateTranSltItem, value);
                if (value != null) {
                    OnOperateTranSelectChanged(value);
                }
            }
        }

        private ObservableCollection<GetOperateTranCompLstResult> _OperateTranCompLst;
        public ObservableCollection<GetOperateTranCompLstResult> OperateTranCompLst {
            get { return _OperateTranCompLst; }
            set { Set(() => OperateTranCompLst, ref _OperateTranCompLst, value); }
        }

        private ObservableCollection<OpIdentifyFaceCustModel> __CustInfoList;
        public ObservableCollection<OpIdentifyFaceCustModel> CustInfoList {
            get { return __CustInfoList; }
            set { Set(() => CustInfoList, ref __CustInfoList, value); }
        }

        public OpIdentifyFaceCustModel _SelectedCustInfoItem;
        public OpIdentifyFaceCustModel SelectedCustInfoItem {
            get { return _SelectedCustInfoItem; }
            set {
                Set(() => SelectedCustInfoItem, ref _SelectedCustInfoItem, value);
                if (_SelectedCustInfoItem != null) {
                    if (CurrentSelectedCustRID != _SelectedCustInfoItem.wCustomerRID) {
                        IsRunSearchCommand = false;
                        UcPagerVM.PageNum = 1;
                        IsRunSearchCommand = true;
                    }
                    GetSimilarCustOperateDtl(_SelectedCustInfoItem.wCustomerRID);
                    CurrentSelectedCustRID = _SelectedCustInfoItem.wCustomerRID;
                }
            }
        }

        private RollsMary.Base.ViewModel.UserControls.UcPagerViewModel _UcPagerVM;
        public RollsMary.Base.ViewModel.UserControls.UcPagerViewModel UcPagerVM {
            get {
                if (_UcPagerVM == null) {
                    _UcPagerVM = new Base.ViewModel.UserControls.UcPagerViewModel();
                    _UcPagerVM.PropertyChanged += _UcPagerVM_PropertyChanged;
                }
                return _UcPagerVM;
            }
        }

        private string _custCurrency;
        public string CustCurrency { get { return _custCurrency; } set { Set(() => CustCurrency, ref _custCurrency, value); } }

        private decimal _custFxRat;
        public decimal CustFxRat { get { return _custFxRat; } set { Set(() => CustFxRat, ref _custFxRat, value); } }

        private string _capitalCurrCode;
        public string CapitalCurrCode { get { return _capitalCurrCode; } set { Set(() => CapitalCurrCode, ref _capitalCurrCode, value); } }

        private decimal _capitalFxRate;
        public decimal CapitalFxRate { get { return _capitalFxRate; } set { Set(() => CapitalFxRate, ref _capitalFxRate, value); } }

        private decimal _ttlCapital;
        public decimal TtlCapital { get { return _ttlCapital; } set { Set(() => TtlCapital, ref _ttlCapital, value); } }

        private decimal _totalGameRolling;
        public decimal TotalGameRolling { get { return _totalGameRolling; } set { Set(() => TotalGameRolling, ref _totalGameRolling, value); } }

        private decimal _ttlWinLoss;
        public decimal TtlWinLoss { get { return _ttlWinLoss; } set { Set(() => TtlWinLoss, ref _ttlWinLoss, value); } }

        private decimal _agentCommRate;
        public decimal AgentCommRate { get { return _agentCommRate; } set { Set(() => AgentCommRate, ref _agentCommRate, value); } }

        private string _outsideRefNo;
        public string OutsideRefNo { get { return _outsideRefNo; } set { Set(() => OutsideRefNo, ref _outsideRefNo, value); } }

        private Visibility _visOutsideRefNo = Visibility.Collapsed;
        public Visibility VisOutsideRefNo { get { return _visOutsideRefNo; } set { Set(() => VisOutsideRefNo, ref _visOutsideRefNo, value); } }

        private int _totalGameCount;
        public int TotalGameCount { get { return _totalGameCount; } set { Set(() => TotalGameCount, ref _totalGameCount, value); } }

        private bool __IsOpBusy;
        public bool IsOpBusy {
            get { return __IsOpBusy; }
            set { Set(() => IsOpBusy, ref __IsOpBusy, value); }
        }

        /// <summary>
        /// 用於改變UcPagerVM.PageNum時,判斷_UcPagerVM_PropertyChanged是否需要LoadData.
        /// </summary>
        private bool __IsRunSearchCommand = false;
        public bool IsRunSearchCommand {
            get { return __IsRunSearchCommand; }
            set { Set(() => IsRunSearchCommand, ref __IsRunSearchCommand, value); }
        }

        private Visibility _IsCustInfoListVisibility = Visibility.Collapsed;
        public Visibility IsCustInfoListVisibility { get { return _IsCustInfoListVisibility; } set { Set(() => IsCustInfoListVisibility, ref _IsCustInfoListVisibility, value); } }

        private long _CurrentSelectedCustRID;
        public long CurrentSelectedCustRID { get { return _CurrentSelectedCustRID; } set { Set(() => CurrentSelectedCustRID, ref _CurrentSelectedCustRID, value); } }

        #endregion

        #region ICommand
        private ICommand _EditGrid;
        public ICommand EditGrid {
            get {
                if (_EditGrid == null) {
                    _EditGrid = new RelayCommand<GetOperateTranDtl_ByCustomerListResult>(OnEditGrid);
                }
                return _EditGrid;
            }
        }

        private ICommand _ContinueCommand;
        public ICommand ContinueCommand {
            get {
                if (_ContinueCommand == null) {
                    _ContinueCommand = new RelayCommand<object>((param) => ContinueData((GetOperateTranDtl_ByCustomerListResult)param));
                }
                return _ContinueCommand;
            }
        }


        #endregion

        #region public function
        #endregion

        #region private function
        private void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                case "SortParam":
                    if (IsRunSearchCommand) {
                        LoadData();
                    }

                    break;
            }
        }
        private void OnOperateTranSelectChanged(GetOperateTranDtl_ByCustomerListResult pRecord) {
            if (pRecord != null) {
                CustCurrency = pRecord.wLastSeqCustCurrencyCName;
                CustFxRat = (pRecord.wLastSeqCustFxRate ?? 0);
                CapitalCurrCode = pRecord.wLastSeqCapitalCurrencyCName;
                CapitalFxRate = (pRecord.wLastSeqCapitalFxRate ?? 0);
                TtlCapital = Utils.GetValueByBase(pRecord.wLastSeqCapital);
                TotalGameRolling = Utils.GetValueByBase(pRecord.wTotalCurRolling);
                TtlWinLoss = Utils.GetValueByBase(pRecord.wTotalCurWinLoss);
                AgentCommRate = (pRecord.wLastSeqCommRate ?? 0);
                if (!string.IsNullOrEmpty(pRecord.wRefNoOutside)) {
                    VisOutsideRefNo = Visibility.Visible;
                    OutsideRefNo = pRecord.wRefNoOutside.ToString();
                } else {
                    VisOutsideRefNo = Visibility.Collapsed;
                }

                LoadOpTranComp(pRecord.wOperateTranRID, pRecord.RowID);
                LoadOpTranCount(pRecord.wHRowID);
            }

        }
        private void InitControl() {
            _spvm.Reset();
            _spvm.wText1 = "";
            _spvm.UcPhotoUploadVM.ReSet();
            IsCustInfoListVisibility = Visibility.Collapsed;
            UcPagerVM.RecordCount = 0;

            ClearAll();
        }


        private void ClearAll() {
            if (CustInfoList != null) {
                CustInfoList.Clear();
            }
            if (OperateTranLst != null) {
                OperateTranLst.Clear();
            }

            if (OperateTranLst == null || OperateTranLst.Count == 0) {
                CustCurrency = string.Empty;
                CustFxRat = 0;
                CapitalCurrCode = string.Empty;
                CapitalFxRate = 0;
                TtlCapital = 0;
                TotalGameRolling = 0;
                TtlWinLoss = 0;
                AgentCommRate = 0;
                VisOutsideRefNo = Visibility.Collapsed;
                if (OperateTranCompLst != null) {
                    OperateTranCompLst.Clear();
                }
                TotalGameCount = 0;
                // LoadOpTranComp(pRecord.wOperateTranRID, pRecord.RowID);
                //LoadOpTranCount(pRecord.wHRowID);
            }

        }

        /// <summary>
        /// 讀取相似客人
        /// </summary>
        private async void LoadData() {
            string _fileName = _spvm.UcPhotoUploadVM.wFilePath;

            DetectFaceModel _df = new DetectFaceModel();
            //有圖片
            if (!string.IsNullOrEmpty(_fileName)) {
                System.Drawing.Image _image = System.Drawing.Image.FromFile(_fileName);
                System.Drawing.Image _newImage = Utils.ScaleImage(_image, (int)ConstantString.IMAGERESOLUTION_FOR_DETECTFACE, (int)ConstantString.IMAGERESOLUTION_FOR_DETECTFACE);
                byte[] _result = Utils.ImageToByteArray(_newImage);
                System.Drawing.Size _imageSize = Utils.GetImageSize(_result);
                _df = new DetectFaceModel() {
                    image_byte_array = _result,
                    image_width = _imageSize.Width,
                    image_height = _imageSize.Height,
                    max_image_size = 300
                };

                GetDetectFaceRt _rt = new GetDetectFaceRt();
                _rt.bMainCompNo = LoginInfo.wCompMainNo;
                // _rt.pRefNo = _spvm.wText1.Trim();
                _rt.pDetectFaceModel = _df;
                if (IsCustInfoListVisibility == Visibility.Visible) {
                    IsOpBusy = true;
                } else {
                    IsBusy = true;
                }

                try {
                    GetIdentifyFaceRp _getIdentifyFaceRp = await __repositoryDb.GetOperateTranCustInfo(_rt);
                    if (_getIdentifyFaceRp.msg == "OK") {
                        if (_getIdentifyFaceRp != null && _getIdentifyFaceRp.wRecordCount > 0) {
                            //_getIdentifyFaceRp.wLst.ToList().ForEach(r => r.wCustCName = r.wAgentCode_Display + " " + r.wCustCName);
                            CustInfoList = new ObservableCollection<OpIdentifyFaceCustModel>(_getIdentifyFaceRp.wLst.ToList());

                            //默認讀取第一條客人的營運信息
                            SelectedCustInfoItem = string.IsNullOrEmpty(_spvm.wText1) ? _getIdentifyFaceRp.wLst.FirstOrDefault() : (_getIdentifyFaceRp.wLst.Select(s => s.wRefNo).Contains(_spvm.wText1) ? _getIdentifyFaceRp.wLst.Where(r => r.wRefNo == _spvm.wText1).FirstOrDefault() : _getIdentifyFaceRp.wLst.FirstOrDefault());
                            if (SelectedCustInfoItem == null) {
                                SelectedCustInfoItem = CustInfoList.FirstOrDefault();
                            }
                            IsCustInfoListVisibility = Visibility.Visible;
                            if (_spvm != null) {
                                _spvm.ShowShortSearchPanel();
                            }
                        } else {
                            if (CustInfoList != null) {
                                CustInfoList.Clear();
                            }
                            UcPagerVM.RecordCount = 0;
                            IsCustInfoListVisibility = Visibility.Collapsed;
                            ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                        }

                    }
                } catch (Exception ex) {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + ex.Message);
                } finally {
                    if (IsCustInfoListVisibility == Visibility.Visible) {
                        IsOpBusy = false;
                    } else {
                        IsBusy = false;
                    }
                }
            } else {
                //只填寫單號
                try {
                    IsCustInfoListVisibility = Visibility.Collapsed;
                    if (CustInfoList != null) {
                        CustInfoList.Clear();
                    }
                    GetSimilarCustOperateDtl(new List<long>(), _spvm.wText1);
                } catch (Exception _ex) {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _ex.Message);
                }
            }



        }

        private async void GetSimilarCustOperateDtl(long pCustomerRID) {
            List<long> _customerList = new List<long>();
            _customerList.Add(pCustomerRID);
            GetSimilarCustOperateDtl(_customerList, _spvm.wText1);
        }
        /// <summary>
        /// 讀取相似客人的營運信息
        /// </summary>
        /// <param name="pCust"></param>
        private async void GetSimilarCustOperateDtl(List<long> pCustomerList, string pRefNo) {
            if (OperateTranLst != null) {
                OperateTranLst.Clear();
            }

            List<Share.Models.OpKeyModel> _rowIDLst = new List<OpKeyModel>();
            if (pCustomerList != null && pCustomerList.Count() > 0) {
                pCustomerList.ForEach(r => _rowIDLst.Add(new OpKeyModel() { RowID = r }));
            }

            GetOperateTranDtl_ByCustomerListRt _rt = new GetOperateTranDtl_ByCustomerListRt() {
                pCustomerList = _rowIDLst.ToArray(),
                pRefNo = pRefNo,//_spvm.wText1,
                bPageNum = _UcPagerVM.PageNum,
                bPageSize = _UcPagerVM.PageSize,
                bSort = _UcPagerVM.SortParam

            };
            IsBusy = true;
            try {
                GetOperateTranDtl_ByCustomerListRp _rp = await __repositoryDb.GetOperateTranDtl_ByCustomerList(_rt);
                if (_rp.msg == "OK") {
                    if (_rp.wRecordCount > 0) {
                        OperateTranLst = new ObservableCollection<GetOperateTranDtl_ByCustomerListResult>(_rp.wLst);
                        OperateTranSltItem = OperateTranLst.FirstOrDefault();
                        UcPagerVM.RecordCount = _rp.wLst.Select(r => r.wCnt).FirstOrDefault() ?? 0;
                    } else {
                        UcPagerVM.RecordCount = 0;
                        if (OperateTranLst != null) {
                            OperateTranLst.Clear();
                        }
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + ex.Message);
            } finally {
                IsBusy = false;
            }
        }


        private async void LoadOpTranComp(long pOperateTranRID, long pOperateTranDtlRID) {
            var rt = new GetOperateTranCompLstRt() { pOperateTranRID = pOperateTranRID, pOperateTranDtlRID = pOperateTranDtlRID, bSort = string.Empty };
            var rp = await __repositoryDb.GetOperateTranCompLst(rt);

            if (rp.msg != "OK") {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + rp.msg);
                return;
            } else {
                if (rp.wRecordCount > 0) {
                    OperateTranCompLst = new ObservableCollection<GetOperateTranCompLstResult>(rp.wLst);
                } else {
                    if (OperateTranCompLst != null) {
                        OperateTranCompLst.Clear();
                    }
                }
            }
        }
        private async void LoadOpTranCount(long pHRowID) {
            var rt = new GetOperateTranCountRt() { pHRowID = pHRowID };
            var rp = await __repositoryDb.GetOperateTranCount(rt);
            if (rp.msg != "OK") {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + rp.msg);
                return;
            } else {
                TotalGameCount = rp.wCount;
            }
        }
        private void OnEditGrid(GetOperateTranDtl_ByCustomerListResult pRecord) {
            CreatePage(typeof(OperateTranDtlView).Module.Name, typeof(OperateTranDtlView).FullName, ViewModelCode.OPERATETRANDTL, new ModelBase() { bRowID = pRecord.RowID, bData = pRecord, bRefNo = pRecord.wRefNo }, ActionType.EDIT);
        }
        private void ContinueData(GetOperateTranDtl_ByCustomerListResult pRecord) {
            CreatePage(typeof(OperateTranDtlView).Module.Name, typeof(OperateTranDtlView).FullName, ViewModelCode.OPERATETRANDTL, new ModelBase { bRowID = pRecord.RowID, bData = pRecord, bRefNo = pRecord.wRefNo }, ActionType.CONTINUE);
        }

        #endregion


        #region 導出Excel
        public void OnExportData() {
            if (OperateTranLst.Count > 0) {
                string _refNoLst = "";
                List<OpRefNoModel> _refNoList = new List<OpRefNoModel>();
                var _lst = (from t in OperateTranLst
                            group t by new {
                                t.wRefNo
                            } into op
                            orderby op.Max(s => s.wEndDate) descending
                            select new {
                                op.Key
                            }).Take(5).ToList();


                foreach (var item in _lst) {
                    string _refNo = item.Key.wRefNo.ToString();
                    _refNoLst += _refNo + ",";
                }

                string strExtend = string.Format("pReport={0}&pRefNo={1}",
                                                "OPERATETRANCUSTENQUIRYRPT", _refNoLst);
                Call_ExcelExport(strExtend, base.FunctionCd);
            }
        }

        private async void Call_ExcelExport(string pParam, string pFunctionCd = null, int filterRowNumber = 0) {
            string _taskKey = Variable.Get_IncrementTaskKey("Report");
            bool _isNoData = false;
            GetExcelExportRp _grp = new GetExcelExportRp();

            try {
                GenAccessTokenRp _rp = await __repositoryDb.GenAccessToken(pParam);

                if (_rp == null) return;
                if (_rp.msg == ConstantString.STR_OK) {
                    this.IsBusy = true;
                    SetTaskInProgress(true, "Excel", _taskKey, Utils.GetLangByKey("type" + pFunctionCd + "_Report"), true, null, "", "", null);
                    _grp = await __repositoryDb.GetExcelExport(_rp.bToken);
                    if (_grp.msg == "OK") {
                        if (_grp.pData == null || _grp.pData.Length == 0) {
                            _isNoData = true;
                            throw new RollsMary.Share.Helper.CustomException(Lang.global_msgNoRecord);
                        }

                        Open_Files(_grp.pData, pFunctionCd, ExportFileType.EXCEL, 0);
                    } else {
                        _isNoData = true;
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _grp.msg);
                    }
                } else {
                    //AppMessages.StatusMessage.Send(new StatusChangeMessage() { Message = _rp.msg });
                }
            } catch (RollsMary.Share.Helper.CustomException _ce) {
                _isNoData = true;
                ShowMessage(_ce.dialogType, _ce.Message);
            } catch (Exception ex) {
                _isNoData = true;
                throw ex;
            } finally {
                this.IsBusy = false;
                bool _isShowMsg = (_isNoData) ? false : true;
                bool _isRemoveProgress = (_isNoData) ? true : false;
                SetTaskInProgress(false, "Excel", _taskKey, Utils.GetLangByKey("type" + pFunctionCd + "_Report"), true, new ModelBase() { bData = _grp.pData, bFunctionCd = pFunctionCd, bActionType = ActionType.EXPORT }, "RollsMary.Report.dll", "RollsMary.Report.View.ReportOperationView", null, _isRemoveProgress, _isShowMsg);
            }
        }
        #endregion
    }
}
