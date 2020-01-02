using GalaSoft.MvvmLight.Command;
using Newtonsoft.Json;
using RollsMary.Base.Model;
using RollsMary.Base.View.Popup;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Models.SMS;
using RollsMary.Share.Resources;
using RollsMary.SMS.SMSService;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Windows.Input;

namespace RollsMary.Base.ViewModel.Popup {
    public class PopupSMSPendingListViewModel : ViewModelBase {

        public override void Cleanup() {
            if (_UcPagerVM != null) {
                _UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
                _UcPagerVM.Cleanup();
            }
            if (_spvm != null) {
                _spvm.Cleanup();
            }
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PopupSMSPreviewViewModel>(TypeKey);
        }

        private SMS.ViewModel.SMSProcess smsDomainService = new SMS.ViewModel.SMSProcess();
        public PopupSMSPendingListViewModel() {
        }
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.POPUPSMSPENDINGLIST;
            ModuleTitle = Lang.txtPopupSMSManualPendingListTitle;
            this.TitleName = Lang.txtPopupSMSManualPendingListTitle;
            base.Set_ViewModel();
        }

        #region getter and setter

        private GetManualPendingSMSListDomainResult[] _SMSLst;
        public GetManualPendingSMSListDomainResult[] SMSLst { get { return _SMSLst; } set { Set(() => SMSLst, ref _SMSLst, value); } }

        private SearchPanelViewModel _spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (_spvm == null) {
                    _spvm = new SearchPanelViewModel(this.FunctionCd);
                    _spvm.SearchPanelModel = new List<SearchPanelModel>();
                    //日期
                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.DateTimePeriod2,
                        pSeq = 4,
                        pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel,
                        pDatePeriod_txtDatePeriod = Lang.wDate,
                        pDatePeriod_IsShowDateShift = false,
                        pDatePeriod_IsShowTime = false
                    });
                }
                return _spvm;
            }
        }

        private UcPagerViewModel _UcPagerVM;
        public UcPagerViewModel UcPagerVM {
            get {
                if (_UcPagerVM == null) {
                    _UcPagerVM = new UcPagerViewModel();
                    _UcPagerVM.PageSize = 15;
                    _UcPagerVM.PropertyChanged += _UcPagerVM_PropertyChanged;
                }
                return _UcPagerVM;
            }
        }
        #endregion

        //commands
        #region "commands"
        private ICommand __editGrid;
        public ICommand editGrid {
            get {
                if (__editGrid == null) {
                    __editGrid = new RelayCommand<object>((param) => EditData(param));
                }
                return __editGrid;
            }
        }

        private void EditData(object pRecord) {
            GetManualPendingSMSListDomainResult rec = pRecord as GetManualPendingSMSListDomainResult;
            ModelBase _param = new ModelBase() { bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.POPUPSMSPREVIEW, bRowID = rec.RowID };
            CreatePopup(typeof(PopupSMSPreviewView), SMSTemplateType.SMS_MANUAL, _param, true, _param.bActionType);
            LoadData();
        }
        #endregion "commands"

        //functions
        #region "functions"
        public override bool Before_SearchCommand() {
            SearchStr = _spvm.GetSearchStr();

            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            SearchStr_Org = _spvm.GetSearchStr();

            _UcPagerVM.PageNum = 1;

            base.Run_SearchCommand();
        }

        private async void LoadData() {
            IsBusy = true;
            GetManualPendingSMSListRt _rt = new GetManualPendingSMSListRt() {
                pStartDateTime = _spvm.UcDateTimePeriod2VM?.wFmDate,
                pEndDateTime = _spvm.UcDateTimePeriod2VM?.wToDate,
                pPage = UcPagerVM.PageNum,
                pPageSize = UcPagerVM.PageSize,
            };

            try {
                GetManualPendingSMSListRp rtn = await smsDomainService.GetManualPendingSMSListAsync(_rt);
                if (rtn?.wLst != null) {
                    if (rtn.wLst.Any()) {
                        int recordCount = 0;
                        SMSLst = rtn.wLst.Select(r => {
                            recordCount = r.RecordCount ?? 0;
                            var jsonRequest = JsonConvert.DeserializeObject<SetSUNERPManualScheduleJsonRequest>(r.JsonRequest);
                            return new GetManualPendingSMSListDomainResult(r.RowID, r.ActionDT, jsonRequest.pMessage, jsonRequest.pRemark);
                        }).ToArray();
                        UcPagerVM.RecordCount = recordCount;
                        if (_spvm != null) {
                            _spvm.ShowShortSearchPanel();
                        }
                    } else {
                        UcPagerVM.RecordCount = 0;
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, string.Format("{0}{1}{2}", Lang.global_msgError, Environment.NewLine, rtn.msg));
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, ex.Message);

            } finally {
                IsBusy = false;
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
        #endregion "functions"

    }
}
