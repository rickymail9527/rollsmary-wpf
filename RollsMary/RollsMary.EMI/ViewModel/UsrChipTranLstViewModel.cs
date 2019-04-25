using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.EMI.EMIService;
using RollsMary.EMI.Service;
using RollsMary.EMI.View;
using RollsMary.EMI.View.Popup;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows.Input;

namespace RollsMary.EMI.ViewModel {

    public class UsrChipTranLstViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (_UcPagerVM != null) {
                _UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
                _UcPagerVM.Cleanup();
            }
            _spvm.Cleanup();
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UsrChipTranLstViewModel>(TypeKey);
        }

        private EMIRepository _repository = new EMIRepository();

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.USRCHIPTRANLST;

            //TitleName = Lang.txtChipTranI;
            base.Set_ViewModel();
        }

        public override void Preload() {
            if (ParamIn != null) {
                FunctionCd = ViewModelCode.USRCHIPTRANLST;
                TitleName = Lang.txtUsrChipTran;
                this.wType = 'B';

                //if (_spvm != null) {
                //    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                //        pSeq = 7,
                //        pControl = SearchControl.CheckBox2,
                //        pVisibility = true,
                //        pParentPanel = ParentPanel.NormalPanel,
                //        pCheckBox_Text = Lang.txtShowInternal
                //    });

                //    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                //        pSeq = 8,
                //        pControl = SearchControl.CheckBox3,
                //        pVisibility = true,
                //        pParentPanel = ParentPanel.NormalPanel,
                //        pCheckBox_Text = Lang.txtIsForeignGrp
                //    });
                //}
            }

            foreach (CommandLst command in Enum.GetValues(typeof(CommandLst))) {
                Set_CommandEnable(command, true, false);
            }

            Run_Base_Command(CommandLst.SearchCommand);
            base.Preload();
        }

        private ObservableCollection<GetUsrChipTranResult> _ChipTranResult;
        public ObservableCollection<GetUsrChipTranResult> ChipTranResult { get { return _ChipTranResult; } set { Set(() => ChipTranResult, ref _ChipTranResult, value); } }

        private char _wType;

        public char wType {
            get { return _wType; }
            set {
                Set(() => wType, ref _wType, value);
            }
        }

        //Search Panel Binding
        private SearchPanelViewModel _spvm;

        public SearchPanelViewModel SearchPanelVM {
            get {
                if (_spvm == null) {
                    _spvm = new SearchPanelViewModel(this.FunctionCd);
                    _spvm.SearchPanelModel = new List<Base.Model.SearchPanelModel>();
                    //_spvm.SearchPanelModel.Add(new SearchPanelModel {
                    //    pSeq = 1,
                    //    pVisibility = true,
                    //    pControl = SearchControl.Text1,
                    //    pParentPanel = ParentPanel.NormalPanel,
                    //    pText_Text = Lang.txtStaffName
                    //});
                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pSeq = 1,
                        pControl = SearchControl.UsrId,
                        pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel

                    });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.Company,
                        pSeq = 3,
                        pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel,
                        pCompIsShowAllLocation = false
                    });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.DateTimePeriod,
                        pSeq = 4,
                        pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel
                    });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pSeq = 5,
                        pControl = SearchControl.CheckBox1,
                        pVisibility = false,
                        pParentPanel = ParentPanel.NormalPanel,
                        pCheckBox_Text = Lang.txtShowStoreOutstanding
                    });

                    //_spvm.SearchPanelModel.Add(new SearchPanelModel {
                    //    pSeq = 6,
                    //    pControl = SearchControl.Text2,
                    //    pVisibility = true,
                    //    pParentPanel = ParentPanel.NormalPanel,
                    //    pText_Text = Lang.global_txtDepositor
                    //});

                    _spvm.UcDateTimePeriodVM.IsShowSecond = true;
                }
                return _spvm;
            }
        }

        //Command Function
        //Just override the command which you use.
        public override void Run_ResetCommand() {
            _spvm.Reset();
            Run_Base_Command(CommandLst.SearchCommand);
            base.Run_ResetCommand();
        }

        public override bool Before_SearchCommand() {
            SearchStr = _spvm.GetSearchStr();
            //__PageAgentCodeIn = _spvm.UcAgentCodeVM.wAgentCodeIn;

            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            //Set_Transfer(new Share.Models.TransferModel(), true);
            SearchStr_Org = _spvm.GetSearchStr();
            UcPagerVM.PageNum = 1;
            base.Run_SearchCommand();
        }

        public override void Run_AddCommand() {
            //CreatePopup(typeof(FinancialCentreView), "FINANCIALCENTRE_RTN", new FinancialCentreModel { pDisplayType = wType == 'B' ? FinancialDisplayType.CHIP_B : FinancialDisplayType.CHIP_I_DEPOSIT }, true, ActionType.INSERT, false);
            base.Run_AddCommand();
        }

        public override void Run_ExportCommand() {
            OnExcelReport();
            base.Run_ExportCommand();
        }

        //public override void Run_ListViewExportCommand(object pListView) {
        //    base.Base_ListViewExport<GetUsrChipTranResult>(pListView);
        //}

        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            Run_Base_Command(CommandLst.SearchCommand);
        }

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

        private ICommand _PopDetail;

        public ICommand PopDetail {
            get {
                if (_PopDetail == null) {
                    _PopDetail = new RelayCommand<object>((param) => OnPopDetail(param));
                }
                return _PopDetail;
            }
        }

        private ICommand __withdrawGrid;

        public ICommand withdrawGrid {
            get {
                if (__withdrawGrid == null) {
                    __withdrawGrid = new RelayCommand<object>((param) => WithdrawData(param));
                }
                return __withdrawGrid;
            }
        }

        #region Function

        private async void LoadData() {
            try {
                IsBusy = true;
                GetUsrChipTranRp _u = await _repository.GetUsrChipTranAsync(new GetUsrChipTranRt() {
                    //pUsrRid = 0,
                    //pUsrCName = _spvm.wText1,
                    pUsrRid = _spvm.UcStaffVM.wRowId,
                    pUsrCName = _spvm.UcStaffVM.wDepositor,
                    pLineGrp = LoginInfo.wLineGrp,
                    pLocation = _spvm.UcCompanyVM.wLocation,
                    pLocationGrp = "",
                    pCompNo = _spvm.UcCompanyVM.wCompNo,
                    bCageCodeIn = _spvm.UcCompanyVM.wCageCodeIn,
                    pCurrCode = _spvm.UcCompanyVM.wCurrCode,
                    pFmDate = _spvm.UcDateTimePeriodVM.wFmDateTime,
                    pToDate = _spvm.UcDateTimePeriodVM.wToDateTime,
                    pType = wType,
                    pStatus = wType == 'B' ? 'O' : _spvm.wCheckBox1 == "Y" ? 'O' : ' ',
                    pTranType = (wType == 'I' && _spvm.wCheckBox1 == "Y") ? "CS" : "",
                    pIsInternal = _spvm.wCheckBox2,
                    pIsForeignGrp = _spvm.wCheckBox3,
                    bPageNum = _UcPagerVM.PageNum,
                    bPageSize = _UcPagerVM.PageSize,
                    bSort = _UcPagerVM.SortParam
                });
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        ChipTranResult = new ObservableCollection<GetUsrChipTranResult>(_u.wLst);
                        _UcPagerVM.RecordCount = ChipTranResult.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                        if (_spvm != null) {
                            _spvm.ShowShortSearchPanel();
                        }
                    } else {
                        if (ChipTranResult != null)
                            ChipTranResult.Clear();

                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }
            } finally {
                IsBusy = false;
            }
        }

        private void EditData(object pRecord) {
            CreatePopup(typeof(UsrChipTranDtlView), "USRCHIPTRANDTL", new FinancialCentreModel {
                pDisplayType = wType == 'B' ? FinancialDisplayType.CHIP_B : FinancialDisplayType.CHIP_I_DEPOSIT,
                bRowID = ((GetUsrChipTranResult)pRecord).RowID,
                bAgentCodeIn = ((GetUsrChipTranResult)pRecord).wAgentCodeIn
            }, true, ActionType.EDIT, false);
        }

        private void OnPopDetail(object pRecord) {
            IsBusy = true;
            CreatePopup_TransferAllTran(((GetUsrChipTranResult)pRecord).wGuid, "EMI");
        }

        private void WithdrawData(object pRecord) {
            CreatePopup(typeof(UsrChipTranWithdrawView), typeof(UsrChipTranWithdrawView).Name, new ModelBase {
                bActionType = ActionType.UPDATE
            }, true, ActionType.UPDATE, false);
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

        private void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (e.PropertyName == "PageNum"
                || e.PropertyName == "PageSize"
                || e.PropertyName == "SortParam") {
                if (SearchStr_Org != _spvm.GetSearchStr()) {
                    Run_Base_Command(CommandLst.SearchCommand);
                } else {
                    LoadData();
                }
            }
        }

        private void OnExcelReport() {
            string strExtend = string.Empty;
            if (FunctionCd == ViewModelCode.CHIPTRAN_B_LST) {
                strExtend = string.Format("pReport={0}&pAgentCName={1}&pCompNo={2}&pAgentCodeIn={3}"
                                                    + "&pFDate={4}&pTDate={5}"
                                                    + "&pType={6}&pTranType={7}&pLineGrp={8}&pCustCName={9}&pCurrCode={10}&pLocationGrp={11}&pDepositor={12}&pCageCodeIn={13}"
                                                    , "rChipTranBReport", (SearchPanelVM.wText1 != "") ? SearchPanelVM.wText1 : ((SearchPanelVM.UcAgentCodeVM != null) ? SearchPanelVM.UcAgentCodeVM.wAgentCName : ""), SearchPanelVM.UcCompanyVM.wCompNo, SearchPanelVM.UcAgentCodeVM.wAgentCodeIn
                                                    , (SearchPanelVM.UcDateTimePeriodVM.wFmTime == null) ? "" : ((DateTime)SearchPanelVM.UcDateTimePeriodVM.wFmTime).ToString(ConstantString.STR_DATETIME), (SearchPanelVM.UcDateTimePeriodVM.wToTime == null) ? "" : ((DateTime)SearchPanelVM.UcDateTimePeriodVM.wToTime).ToString(ConstantString.STR_DATETIME)
                                                    , "B", "", LoginInfo.wLineGrp, "", (SearchPanelVM.UcCompanyVM.wCurrCode == null) ? "HKD" : SearchPanelVM.UcCompanyVM.wCurrCode, "", SearchPanelVM.wText2, SearchPanelVM.UcCompanyVM.wCageCodeIn);
            } else if (FunctionCd == ViewModelCode.CHIPTRAN_I_LST) {
                strExtend = string.Format("pReport={0}&pAgentCName={1}&pCompNo={2}&pAgentCodeIn={3}"
                                            + "&pFDate={4}&pTDate={5}"
                                            + "&pType={6}&pTranType={7}&pLineGrp={8}&pStatus={9}&pDepositor={10}&pCageCodeIn={11}"
                                            , "rChipTranReport", _spvm.wText1, _spvm.UcCompanyVM.wCompNo, _spvm.UcAgentCodeVM.wAgentCodeIn
                                            , (SearchPanelVM.UcDateTimePeriodVM.wFmTime == null) ? "" : ((DateTime)SearchPanelVM.UcDateTimePeriodVM.wFmTime).ToString(ConstantString.STR_DATETIME), (SearchPanelVM.UcDateTimePeriodVM.wToTime == null) ? "" : ((DateTime)SearchPanelVM.UcDateTimePeriodVM.wToTime).ToString(ConstantString.STR_DATETIME)
                                            , "I", _spvm.wCheckBox1 == "Y" ? "CS" : "", LoginInfo.wLineGrp,
                                             _spvm.wCheckBox1 == "Y" ? "O" : "", SearchPanelVM.wText2, SearchPanelVM.UcCompanyVM.wCageCodeIn);
            }

            Call_ExcelExport(strExtend, base.FunctionCd);
        }

        private async void Call_ExcelExport(string pParam, string pFunctionCd = null, int filterRowNumber = 0) {
            IsBusy = true;
            try {
                //GenAccessTokenRp _rp = await _repository.GenAccessToken(pParam);
                //if (_rp == null) return;
                //if (_rp.msg == ConstantString.STR_OK) {
                //    GetExcelExportRp _grp = await _repository.GetExcelExport(_rp.bToken);
                //    if (_grp.msg == "OK") {
                //        if (_grp.pData == null || _grp.pData.Length == 0)
                //            throw new CustomException(Lang.global_msgNoRecord);
                //        Open_Files(_grp.pData, pFunctionCd, ExportFileType.EXCEL, 0);
                //    }
                //    else {
                //        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _grp.msg);
                //    }
                //}
                //else {
                //    //AppMessages.StatusMessage.Send(new StatusChangeMessage() { Message = _rp.msg });
                //}
            } catch (CustomException _ce) {
                ShowMessage(_ce.dialogType, _ce.Message);
            } catch (Exception ex) {
                throw ex;
            } finally {
                IsBusy = false;
            }
        }

        #endregion Function

    }
}