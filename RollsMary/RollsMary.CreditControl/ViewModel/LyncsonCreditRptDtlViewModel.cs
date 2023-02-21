using RollsMary.CreditControl.CreditControlService;
using RollsMary.Share.Resources;
using System;
using System.Collections.ObjectModel;
using System.Linq;
using RollsMary.Share.Global.Constants;
using RollsMary.Base.ViewModel;
using RollsMary.Base.Model;
using System.Collections.Generic;
using RollsMary.Share.Models;
using System.Threading.Tasks;
using RollsMary.CreditControl.Service;
using RollsMary.Share.Global;
using RollsMary.Base.ViewModel.UserControls;
using System.ComponentModel;
using Microsoft.Win32;
using System.IO;

namespace RollsMary.CreditControl.ViewModel {
    public class LyncsonCreditRptDtlViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        private CreditControlRepository __repository = new CreditControlRepository();
        public override void Cleanup() {  
            //Clean all the vm which u use in this vm
            if (__UcAgentVM != null) {
                __UcAgentVM.PropertyChanged -= UcAgentVM_PropertyChanged;
                __UcAgentVM.Cleanup();
                __UcAgentVM = null;
            }
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<LyncsonCreditRptDtlViewModel>(TypeKey);
        }
       
        private GetLyncsonReportResult __LyncsonReportData;        
        public GetLyncsonReportResult LyncsonReportData {
            get { return __LyncsonReportData; }
            set { Set(() => LyncsonReportData, ref __LyncsonReportData, value); }
        }

        private bool __IsCompany;
        public bool IsCompany {
            get { return __IsCompany; }
            set { Set(() => IsCompany, ref __IsCompany, value); }
        }
        private void setIsCompany() {
            if (LyncsonReportData.wType == "CORP")
                IsCompany = true;
            else
                IsCompany = false;
        }

        private bool __IsEditable;
        public bool IsEditable {
            get { return __IsEditable; }
            set { Set(() => IsEditable, ref __IsEditable, value); }
        }

        private ObservableCollection<Option> __typelst;
        public ObservableCollection<Option> TypeList {
            get { return __typelst; }
            set { Set(() => TypeList, ref __typelst, value); }
        }

        private ObservableCollection<Option> __statuslst;
        public ObservableCollection<Option> StatusList {
            get { return __statuslst; }
            set { Set(() => StatusList, ref __statuslst, value); }
        }

        private ObservableCollection<Option> __citylist;
        public ObservableCollection<Option> CityList {
            get { return __citylist; }
            set { Set(() => CityList, ref __citylist, value); }
        }

        private string __statusName;
        public string StatusName {
            get { return GetStatus(__statusName); }
            set { Set(() => StatusName, ref __statusName, value); }
        }

        private UcAgentViewModel __UcAgentVM;
        public UcAgentViewModel UcAgentVM {
            get {
                if (__UcAgentVM == null) {
                    __UcAgentVM = new UcAgentViewModel(this.FunctionCd) {
                        wAgentCodeText = Lang.wActReqForBooking,
                        wAgentCodeMinWidth = 160,
                        IsShowAgentRemark = false,
                    };
                    __UcAgentVM.PropertyChanged += UcAgentVM_PropertyChanged;
                }
                return __UcAgentVM;
            }
        }

        private string __nonceGuid = Guid.NewGuid().ToString();

        private SearchPanelViewModel __searchPanelVM;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (__searchPanelVM == null) {
                    __searchPanelVM = new SearchPanelViewModel(this.FunctionCd) {
                        SearchPanelModel = new List<SearchPanelModel>()
                    };

                    __searchPanelVM.ShowShortSearchPanel();
                }
                return __searchPanelVM;
            }
            private set { Set(() => SearchPanelVM, ref __searchPanelVM, value); }
        }

        public override void Preload() {
            OnLoaded();
            base.Preload();
        }

        private async void OnLoaded() {
            this.IsBusy = true;
            LoadDropDownList();
            if (ParamIn.bActionType == ActionType.UPDATE) {
                IsEditable = false;
                await LoadData(ParamIn.bRowID);
            } else {
                LyncsonReportData = new GetLyncsonReportResult();
                LyncsonReportData.PropertyChanged += LyncsonReportDataPropertyChanged;
                LyncsonReportData.wType = TypeList.FirstOrDefault().Key;
                LyncsonReportData.wStatus = 'U';
                StatusName = "";
                LyncsonReportData.wAgentCodeIn = "";
                IsEditable = true;
            }
            if (LyncsonReportData.wStatus != 'C') {
                Set_CommandEnable(CommandLst.ExportCommand, false);
                Set_CommandVisibilty(CommandLst.ExportCommand);
            }
            IsBusy = false;
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.LYNCSONCREDITRPTDTL;
            ModuleTitle = Lang.typeLYNCSONCREDITRPTDTL_Core;
            base.TitleName = Lang.typeLYNCSONCREDITRPTDTL_Core;
            base.Set_ViewModel();
        }

        private void LoadDropDownList() {
            ObservableCollection<Option> _locationLst = new ObservableCollection<Option>();
            var _mlookupProvi = SysInfo.mLookup.Where(e => e.wType == "PROVI");
            foreach (mLookupModel m in _mlookupProvi) {
                _locationLst.Add(new Option() { Key = m.wCode, Title = m.wTitle });
            }
            CityList = _locationLst;

            ObservableCollection<Option> _StatusLst = new ObservableCollection<Option>();
            var _mlookupStatus = RollsMary.Share.Global.OptionLst.LyncsonCreditRpStatusLst.Options;
            foreach (Option m in _mlookupStatus) {
                _StatusLst.Add(new Option() { Key = m.Key, Title = m.Title });
            }
            StatusList = _StatusLst;

            ObservableCollection<Option> _TypeLst = new ObservableCollection<Option>();
            var _mlookupType = RollsMary.Share.Global.OptionLst.LyncsonCreditRpTypeLst.Options;
            foreach (Option m in _mlookupType) {
                _TypeLst.Add(new Option() { Key = m.Key, Title = m.Title });
            }
            TypeList = _TypeLst;
        }
       
        public override bool Before_SaveCommand() {
        
            if (!ValidateReportRecord()) {
                return false;
            }

            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
           
            long _wUpdBy = base.UpdateUserRid.GetValueOrDefault(0);
            ActionLyncsonReportRt pRt = new ActionLyncsonReportRt() {
                bActionType = ParamIn.bActionType.ToString()[0],
                bNonceToken = __nonceGuid,
                bMainCompNo = LoginInfo.wCompMainNo
            };           
            pRt.pLst = new GetLyncsonReportResult[]{ GetUpdateLyncsonReportResult(_wUpdBy) };
            UpdateReportData(pRt);
            Preload();
            base.Run_SaveCommand();
        }

        public override void Run_ExportCommand() {
            DownloadDocFile(LyncsonReportData);
        }      

        private async Task<GetLyncsonReportRp> GetRptData(long pRowID) {
            var _rt = new GetLyncsonReportRt() {
                pRowID = pRowID
            };
            return pRowID <= 0 ? null : await __repository.GetLyncsonReport(_rt);
        }

        private async void UpdateReportData(ActionLyncsonReportRt _rt) {
            IsBusy = true;            
            ActionLyncsonReportRp _rp = await UpdateData(_rt);
            if (_rp.msg == "OK") {
                ParamIn.bRowID = _rp.wLst[0].RowID ??0;
                ParamIn.bActionType = ActionType.UPDATE;
                Preload();
                ShowMessage(DialogType.Information, Lang.global_msgSuccess);
            }  
            else
                ShowMessage(DialogType.Error, _rp.msg);
            IsBusy = false;
        }

        private async Task<bool> LoadData(long pRowID) {
            bool hasError = false;
            if (pRowID >= 0) {
                try {
                    GetLyncsonReportRp _ReportRp = null;
                   _ReportRp = await GetRptData(pRowID);                  
                    if (_ReportRp.wRecordCount > 0) {
                        LyncsonReportData = new GetLyncsonReportResult();
                        LyncsonReportData.PropertyChanged += LyncsonReportDataPropertyChanged;
                        LyncsonReportData.RowID = _ReportRp.wLst[0].RowID;
                        LyncsonReportData.wAgentCodeIn = _ReportRp.wLst[0].wAgentCodeIn;
                        LyncsonReportData.wCity = _ReportRp.wLst[0].wCity;
                        LyncsonReportData.wName = _ReportRp.wLst[0].wName;
                        LyncsonReportData.wProvince = _ReportRp.wLst[0].wProvince;
                        LyncsonReportData.wCrtBy = _ReportRp.wLst[0].wCrtBy;
                        LyncsonReportData.wCrtDt = _ReportRp.wLst[0].wCrtDt;
                        LyncsonReportData.wDocumentRID = _ReportRp.wLst[0].wDocumentRID;
                        LyncsonReportData.wPersonID = _ReportRp.wLst[0].wPersonID;
                        LyncsonReportData.wLyncsonRID = _ReportRp.wLst[0].wLyncsonRID;
                        LyncsonReportData.wEstReadyDate = _ReportRp.wLst[0].wEstReadyDate;
                        LyncsonReportData.wStatus = _ReportRp.wLst[0].wStatus;
                        LyncsonReportData.wType = _ReportRp.wLst[0].wType;
                        LyncsonReportData.wUpdBy = _ReportRp.wLst[0].wUpdBy;
                        LyncsonReportData.wUpdDt = _ReportRp.wLst[0].wUpdDt;
                        StatusName = _ReportRp.wLst[0].wStatus.ToString(); 
                        //UcAgentVM.wAgentCodeIn = LyncsonReportData.wAgentCodeIn;
                        //if (LyncsonReportData.wStatus != 'C') {
                        //    Set_CommandEnable(CommandLst.ExportCommand, false);
                        //    Set_CommandVisibilty(CommandLst.ExportCommand);
                        //}
                    }                    
                } catch (Exception e) {
                    hasError = true;
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.wBookingFerry, ParamIn.bActionType.ToString(), e.Message));
                }
            } else {
                hasError = true;
                ShowMessage(DialogType.Error, "Error");
            }
            return hasError;
        }

        private GetLyncsonReportResult GetUpdateLyncsonReportResult(long _wUpdBy) {
            GetLyncsonReportResult _LyncsonReportResult = LyncsonReportData;
            _LyncsonReportResult.wType = LyncsonReportData.wType;
            _LyncsonReportResult.wUpdBy = _wUpdBy;
            _LyncsonReportResult.wUpdDt = RollsMary.Share.Utils.Now;
            if (ParamIn.bActionType == ActionType.INSERT) {
                _LyncsonReportResult.wCrtBy = _wUpdBy;
                _LyncsonReportResult.wCrtDt = RollsMary.Share.Utils.Now;
            }
            if (LyncsonReportData.wType == "CORP") {
                _LyncsonReportResult.wPersonID = "";
            } else if (LyncsonReportData.wType == "PERSONAL") {
                _LyncsonReportResult.wCity = "";
                _LyncsonReportResult.wProvince = "";
                //_LyncsonReportResult.wName = "";
            }
            if(_LyncsonReportResult.wAgentCodeIn == null) {
                _LyncsonReportResult.wAgentCodeIn = "";
            }

            return _LyncsonReportResult;
        }

        private async Task<ActionLyncsonReportRp> UpdateData(ActionLyncsonReportRt _rt) {
            return await __repository.ActionLyncsonReport(_rt);
        }

        private void UcAgentVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "wAgentCodeIn":
                    LyncsonReportData.wAgentCodeIn = UcAgentVM.wAgentCodeIn;
                    break;
            }
            RaisePropertyChanged(e.PropertyName);
        }

        public void LyncsonReportDataPropertyChanged(object sender, PropertyChangedEventArgs e) {
            if (e.PropertyName == "wType")
                setIsCompany();
        }

        private bool ValidateReportRecord() {
            if (LyncsonReportData.wType == "PERSONAL") {
                if (LyncsonReportData.wPersonID == null || LyncsonReportData.wPersonID == "") {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.txtIdentifyIDNo)));
                    return false;
                }
            } else {
                if (LyncsonReportData.wCity == null || LyncsonReportData.wCity == "") {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.txtCity)));
                    return false;
                }
                
            }

            if (LyncsonReportData.wName == null || LyncsonReportData.wName == "") {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.txtFirstName)));
                return false;
            }

            return true;
        }
        
        private async Task DownloadDocFile(object pRecord) {
            IsBusy = true;
            GetLyncsonReportResult selectedItem = (GetLyncsonReportResult)pRecord;
            long pRowID = selectedItem.wDocumentRID;
            byte[] _byteFile = Download(selectedItem.RowID.ToString(), pRowID);
            Stream stream = new MemoryStream(_byteFile);
            SaveFileDialog file = new SaveFileDialog();
            file.AddExtension = true;
            file.Filter = "PDF file (*.pdf)|*.pdf";
            file.FileName = pRowID.ToString();
            if (file.ShowDialog() ?? false) {
                if (file.FileName != "") {
                    File.WriteAllBytes(file.FileName, _byteFile);
                    ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                }
            }
            IsBusy = false;
        }
        private string GetStatus(string pStatusCode) {
            if (!string.IsNullOrEmpty(pStatusCode)) {
                return StatusList.Where(x => x.Key == pStatusCode).FirstOrDefault().Title;
            }
            return string.Empty;
        }
    }
}