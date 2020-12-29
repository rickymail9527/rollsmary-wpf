using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using RollsMary.TeleBet.Service;
using RollsMary.TeleBet.TelebetService;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows.Input;

namespace RollsMary.TeleBet.ViewModel {
    public class TelebetRequestAccountLstViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<TelebetRequestAccountLstViewModel>(TypeKey);
        }

        #region private properties
        private ITelebetRepository _repository;

        #endregion private properties

        #region Constructor
        public TelebetRequestAccountLstViewModel(ITelebetRepository pRepository) {
            _repository = pRepository;
        }

        #endregion

        private SearchPanelViewModel _spvm;

        public SearchPanelViewModel SearchPanelVM {
            get {
                if (_spvm == null) {
                    _spvm = new SearchPanelViewModel(this.FunctionCd);
                    _spvm.SearchPanelModel = new List<Base.Model.SearchPanelModel>();

                    _spvm.SearchPanelModel.Add(new SearchPanelModel() { pControl = SearchControl.DateTimePeriod, pSeq = 1, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pDatePeriod_IsShowDateShift = true, pDatePeriod_IsShowTime = true });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Text1, pText_Text = Lang.txtFirstNameTel, pSeq = 2, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Text2, pText_Text = Lang.txtAddress, pSeq = 3, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Text3, pText_Text = Lang.txtTelbDialCode, pSeq = 4, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Text4, pText_Text = Lang.txtTelbTelNumber, pSeq = 5, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.UcList1,
                        pSeq = 6,
                        pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel,
                        pUcList_ItemList = Share.Global.OptionLst.TelebetAccountStatusOptLst.OptionsAll,
                        pUcList_ItemListName = Lang.txtApprovedStatusTelb,
                        pUcList_ShowType = UcListShowType.ComboBox
                    });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.UcList2,
                        pSeq = 7,
                        pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel,
                        pUcList_ItemList = Share.Global.OptionLst.TelebetAccountStatusOptLst.OptionsAll,
                        pUcList_ItemListName = Lang.txtWorldCheckStatus,
                        pUcList_ShowType = UcListShowType.ComboBox
                    });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.UcList3,
                        pSeq = 8,
                        pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel,
                        pUcList_ItemList = Share.Global.OptionLst.TelebetAccountStatusOptLst.OptionsAll,
                        pUcList_ItemListName = Lang.wStatus,
                        pUcList_ShowType = UcListShowType.ComboBox
                    });


                    SetInitSearchPanel();
                }
                return _spvm;
            }
        }

        private void SetInitSearchPanel() {
            //_spvm.UcList1VM.SelectedItem.Key = "";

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

        private ObservableCollection<GetTelebetRequestAccountLstResult> _TelebetRequestAccountLstResult;
        public ObservableCollection<GetTelebetRequestAccountLstResult> TelebetRequestAccountLstResult {
            get { return _TelebetRequestAccountLstResult; }
            set { Set(() => TelebetRequestAccountLstResult, ref _TelebetRequestAccountLstResult, value); }
        }


        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.TELEBETREQUESTACCOUNTLST;
            TitleName = Lang.typeTELEBETREQUESTACCOUNTLST_Core;
            this.TitleName = Lang.typeTELEBETREQUESTACCOUNTLST_Core;

            base.Set_ViewModel();

        }
        public override void Preload() {
            Run_Base_Command(CommandLst.SearchCommand);
            base.Preload();
        }


        public override bool Before_SearchCommand() {
            SearchStr = _spvm.GetSearchStr();

            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            SearchStr_Org = _spvm.GetSearchStr();
            _UcPagerVM.PageNum = 1;
            base.Run_SearchCommand();
        }

        public override void Run_ResetCommand() {
            if (_spvm != null) {
                _spvm.Reset();
                SetInitSearchPanel();
            }
            Run_Base_Command(CommandLst.SearchCommand);
            base.Run_ResetCommand();
        }

        public override bool Before_SaveCommand() {
            //if (ParamIn.bFunctionCd == "CUSTOMERTELBLSTV2")
            if (TelebetRequestAccountLstResult == null || TelebetRequestAccountLstResult.Count == 0) {
                ShowMessage(DialogType.Warning, Lang.txtNoData);
                return false;
            }

            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            SaveData();
            base.Run_SaveCommand();
        }

        private ICommand _ShowCerPhotoCommand;
        public ICommand ShowCerPhotoCommand {
            get {
                if (_ShowCerPhotoCommand == null) {
                    _ShowCerPhotoCommand = new RelayCommand<GetTelebetRequestAccountLstResult>(OnShowCerPhotoCommand);
                }
                return _ShowCerPhotoCommand;
            }
        }

        private ICommand _SendSMSCommand;
        public ICommand SendSMSCommand {
            get {
                if (_SendSMSCommand == null) {
                    _SendSMSCommand = new RelayCommand<GetTelebetRequestAccountLstResult>(OnSendSMSCommand);
                }
                return _SendSMSCommand;
            }
        }
        private void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {

            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                    if (SearchStr_Org != _spvm.GetSearchStr()) {
                        Run_Base_Command(CommandLst.SearchCommand);
                    } else {
                        LoadData();
                    }
                    break;
            }

        }

        private void OnShowCerPhotoCommand(GetTelebetRequestAccountLstResult pData) {
            CreatePopup("RollsMary.TeleBet.dll", "RollsMary.TeleBet.View.Popup.PopupTelebetAccountImgView", "", new ModelBase { bRowID = pData.RowID }, true, ActionType.NONE, true, true);
        }


        private void OnSendSMSCommand(GetTelebetRequestAccountLstResult pData) {
            Check_ActionCodeProcess("EDIT", new ModelBase() { bData = pData, bActionType = ActionType.EDIT, bFunctionCd = "SendSMS" });

        }
        private async void LoadData() {
            IsBusy = true;
            try {

                GetTelebetRequestAccountLstRt pRt = new GetTelebetRequestAccountLstRt();
                pRt.pFormDate = _spvm.UcDateTimePeriodVM.wFmDate;
                pRt.pToDate = _spvm.UcDateTimePeriodVM.wToDate;
                pRt.pFirstName = _spvm.wText1;
                pRt.pAddress = _spvm.wText2;
                pRt.pTelbDialCode = _spvm.wText3;
                pRt.pTelbTel = _spvm.wText4;
                pRt.pApprovedStatus = _spvm.UcList1VM.Key;
                pRt.pWorldCheckStatus = _spvm.UcList2VM.Key;
                pRt.pRecStatus = _spvm.UcList3VM.Key;
                pRt.bPageNum = _UcPagerVM.PageNum;
                pRt.bPageSize = _UcPagerVM.PageSize;

                GetTelebetRequestAccountLstRp _rp = new GetTelebetRequestAccountLstRp();
                _rp = await _repository.GetTelebetRequestAccountLstAsync(pRt);
                if (_rp.msg == "OK" && _rp.wLst.Length > 0) {
                    TelebetRequestAccountLstResult = new ObservableCollection<GetTelebetRequestAccountLstResult>(_rp.wLst);
                    _UcPagerVM.RecordCount = TelebetRequestAccountLstResult[0].wCnt ?? 0;
                    if (_spvm != null) {
                        _spvm.ShowShortSearchPanel();
                    }
                } else {
                    _UcPagerVM.RecordCount = 0;
                    if (TelebetRequestAccountLstResult != null) {
                        TelebetRequestAccountLstResult.Clear();
                    }
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }

            } catch (Exception ex) {
                throw ex;
            } finally {
                IsBusy = false;
            }
        }

        private async void SaveData() {
            SetTelebetRequestAccountStatusRt _rt = new SetTelebetRequestAccountStatusRt();
            List<TelebetAccountStatus> taLst = new List<TelebetAccountStatus>();
            taLst = TelebetRequestAccountLstResult.Select(s => new TelebetAccountStatus {
                RowID = s.RowID,
                ApprovedStatus = s.ApprovedStatus,
                WorldCheckStatus = s.WorldCheckStatus,
                RecStatus = s.RecStatus,
                UpdBy = base.UpdateUserRid ?? 0,
                UpdDt = DateTime.Now,
                RecordState = "U"
            }).ToList();
            _rt.pDataLst = taLst.ToArray();
            var _rp = await _repository.SetTelebetRequestAccountStatusAsync(_rt);
            if (_rp.msg == "OK") {
                ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                Run_SearchCommand();
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rp.msg);
            }
        }


        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            //// Core View
            if (pParam.bFunctionCd == "") {
                //CreateCounterRollingView(pParam);

            } else if (pParam.bFunctionCd == "") {
                // CancelRollingRequest(pParam);


            }
        }

        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            Run_SearchCommand();

            base.OnChild_Closed(pFunctionCd, pRtnType, pRtn);
        }

    }
}

