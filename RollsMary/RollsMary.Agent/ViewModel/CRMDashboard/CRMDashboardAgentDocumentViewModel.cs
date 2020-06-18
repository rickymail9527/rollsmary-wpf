using GalaSoft.MvvmLight.Command;
using Microsoft.Win32;
using RollsMary.Agent.AgentService;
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
using System.ComponentModel;
using System.IO;
using System.Linq;
using System.Windows.Input;
using System.Windows.Media;
using System.Windows.Media.Imaging;

namespace RollsMary.Agent.ViewModel.CRMDashboard {
    public class CRMDashboardAgentDocumentViewModel : RollsMary.Agent.ViewModel.UserControls.UcPopUpControlViewModel {
        public override void Cleanup() {
            if (__UcPagerVM != null) {
                __UcPagerVM.PropertyChanged -= __UcPagerVM_PropertyChanged;
                __UcPagerVM.Cleanup();
            }

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<CRMDashboardAgentAchieveViewModel>(TypeKey);
        }

        #region private properties
        private Service.IAgentRepository __repository;

        public RelayCommand ShowFilterCommand { get; private set; }
        public RelayCommand SearchCommand { get; private set; }
        #endregion

        //Constructor
        public CRMDashboardAgentDocumentViewModel(Service.IAgentRepository pRepository) {
            __repository = pRepository;

            SearchCommand = new RelayCommand(OnSearchCommand);
            ShowFilterCommand = new RelayCommand(ShowFilter);
        }


        #region getter and setter
        //Pass from CRMDashboardViewModel
        private long __rowID;
        public long RowID { get { return __rowID; } set { Set(() => RowID, ref __rowID, value); } }

        private ObservableCollection<GetDocumentByRefRid_MDDResult> __agentDocList;
        public ObservableCollection<GetDocumentByRefRid_MDDResult> AgentDocList {
            get { return __agentDocList; }
            set { Set(() => AgentDocList, ref __agentDocList, value); }
        }

        private UcPagerViewModel __UcPagerVM;

        public UcPagerViewModel UcPagerVM {
            get {
                if (__UcPagerVM == null) {
                    __UcPagerVM = new UcPagerViewModel();
                    __UcPagerVM.PageSize = 4;
                    __UcPagerVM.PageNum = 1;
                    __UcPagerVM.UseNewStyle = true;
                    __UcPagerVM.PropertyChanged += __UcPagerVM_PropertyChanged;
                }
                return __UcPagerVM;
            }
        }

        private SearchPanelV2ViewModel __spvmV2;
        public SearchPanelV2ViewModel SearchPanelV2VM {
            get {
                if (__spvmV2 == null) {
                    __spvmV2 = new SearchPanelV2ViewModel("GetDocumentByRefRid_MDD");
                }
                return __spvmV2;
            }
        }

        private bool __IsDocumentBusy;

        public bool IsDocumentBusy {
            get {
                return __IsDocumentBusy;
            }
            set {
                Set(() => IsDocumentBusy, ref __IsDocumentBusy, value);
                Variable.TypeKeyIsBusyDict[this.TypeKey] = value;
                TypeKey = TypeKey;
                Variable.OnGlobalPropertyChanged(Variable.Type.TypeKeyIsBusy.ToString());
            }
        }

        //private bool __IsShowAgentDocument = true;
        //public bool IsShowAgentDocument { get { return __IsShowAgentDocument; } set { Set(() => IsShowAgentDocument, ref __IsShowAgentDocument, value); } }

        private bool __IsShowFilter = false;
        public bool IsShowFilter { get { return __IsShowFilter; } set { Set(() => IsShowFilter, ref __IsShowFilter, value); } }


        private ICommand _downloadDoc;
        public ICommand DownloadDoc {
            get {
                if (_downloadDoc == null) {
                    _downloadDoc = new RelayCommand<GetDocumentByRefRid_MDDResult>((param) => DownloadDocData(param));
                }
                return _downloadDoc;
            }
        }



        private ICommand _deleteDoc;
        public ICommand DeleteDoc {
            get {
                if (_deleteDoc == null) {
                    _deleteDoc = new RelayCommand<GetDocumentByRefRid_MDDResult>((param) => DeleteDocData(param));
                }
                return _deleteDoc;
            }
        }


        #endregion

        #region private function

        //public void Check_Detail(string DetailTitle) {
        //    switch (DetailTitle) {

        //        case "SHOWAGENTDOCUMENT":
        //            IsShowAgentDocument = true;
        //            if (IsShowAgentDocument) {
        //                __UcPagerVM.PageNum = 1;
        //            }
        //            break;

        //    }

        //    ResetShowDetail(DetailTitle);
        //}

        private async void LoadDocument() {
            try {
                IsDocumentBusy = true;
                GetDocumentByRefRid_MDDRp _Rp = await __repository.GetDocumentByRefRid_MDD(new GetDocumentByRefRid_MDDRt() {
                    pRefRID = RowID,
                    pCategory = FileCategory.AGENT.ToString(),
                    pConditionXML = SearchPanelV2VM.GetSearchXML(),
                    bPageNum = UcPagerVM.PageNum,
                    bPageSize = UcPagerVM.PageSize
                });
                if (_Rp.msg == "OK") {
                    if (_Rp.wRecordCount > 0) {
                        List<GetDocumentByRefRid_MDDResult> _tmp = new List<GetDocumentByRefRid_MDDResult>(_Rp.wLst).ToList();
                        ChangNotInFileTypeLstToOther(_tmp);
                        AgentDocList = new ObservableCollection<GetDocumentByRefRid_MDDResult>(_tmp);
                        UcPagerVM.RecordCount = AgentDocList.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                    } else {
                        AgentDocList = new ObservableCollection<GetDocumentByRefRid_MDDResult>();
                        UcPagerVM.RecordCount = 0;
                    }
                } else {
                    AgentDocList = new ObservableCollection<GetDocumentByRefRid_MDDResult>();
                    ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _Rp.msg);
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _ex.Message);
            } finally {
                IsDocumentBusy = false;
            }

        }

        //private void ResetShowDetail(string DetailTitle) {
        //    IsShowAgentDocument = DetailTitle == "SHOWAGENTDOCUMENT" ? IsShowAgentDocument : false;
        //}

        private void __UcPagerVM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                    LoadDocument();
                    break;
            }
        }

        public void OnSearchCommand() {
            UcPagerVM.PageNum = 1;
        }

        public void ShowFilter() {

            IsShowFilter = !IsShowFilter;
        }

        private void DownloadDocData(GetDocumentByRefRid_MDDResult param) {
            if (param.wType != "OTHER")
                Check_ActionCodeProcess("EXPORT", new ModelBase() { bData = param }, ViewModelCode.UCPHOTOENLARGE);
            else
                Check_ActionCodeProcess("EXPORT", new ModelBase() { bData = param }, ViewModelCode.POPUPUPLOADFILE);
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            switch (pFunctionCd) {
                case ViewModelCode.POPUPUPLOADFILE:
                    if (pActionType == "DELETE") {
                        DeleteAgentDoc(pParam.bData);
                    } else if (pActionType == "EXPORT") {
                        DownLoadAgentDoc(pParam.bData);
                    } else {
                        CreatePopup("RollsMary.Base.dll", "RollsMary.Base.View.Popup.PopupUploadFileView", ViewModelCode.POPUPUPLOADFILE, pParam, true, pParam.bActionType, true, false);
                    }
                    break;
                case ViewModelCode.UCPHOTOENLARGE:
                    if (pActionType == "DELETE") {
                        DeleteAgentDoc(pParam.bData);
                    } else if (pActionType == "EXPORT")
                        DownLoadAgentDoc(pParam.bData);
                    break;
            }
        }

        private void DeleteDocData(GetDocumentByRefRid_MDDResult doc) {
            if (doc.wType != "OTHER")
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = doc }, ViewModelCode.UCPHOTOENLARGE);
            else

                Check_ActionCodeProcess("DELETE", new UploadFileModel() {
                    RowID = (long)doc.RowID,
                    wRefRID = RowID.ToString(),
                    wCategory = FileCategory.AGENT.ToString(),
                    wRefTable = "mAgent",
                    bActionType = ActionType.DELETE,
                    bData = doc
                }, ViewModelCode.POPUPUPLOADFILE);
        }

        private void DownLoadAgentDoc(object bData) {
            var obj = bData as GetDocumentByRefRid_MDDResult;
            if (obj != null && obj.wFileData != null && obj.wFileData.ToArray().Length > 0) {
                var dialog = new SaveFileDialog {
                    FileName = obj.wDocName,
                    DefaultExt = "." + obj.wDocExt,
                    Filter = string.Format("{0}|*.{0}|{1} (*.*)|*.*", obj.wDocExt, Lang.txtAllFiles),
                    FilterIndex = 1
                };
                if (dialog.ShowDialog() ?? false) {
                    try {
                        MemoryStream _ms = new MemoryStream();
                        var _imgExtLst = new List<string> { "jpg", "jpeg", "gif", "png" };

                        if (_imgExtLst.Contains(Convert.ToString(obj.wDocExt).ToLower())) {
                            BitmapSource bitmap = (BitmapSource)new ImageSourceConverter().ConvertFrom(obj.wFileData.ToArray());

                            _ms = new MemoryStream();
                            JpegBitmapEncoder encoder = new JpegBitmapEncoder();
                            encoder.Frames.Add(BitmapFrame.Create(Utils.AddWatermark(bitmap, LoginInfo.wUserId, null)));
                            encoder.Save(_ms);
                        } else {
                            _ms = new MemoryStream(obj.wFileData.ToArray());

                        }

                        using (var stream = dialog.OpenFile()) {
                            var writer = new BinaryWriter(stream);
                            writer.Write(_ms.ToArray());
                        }

                        ShowMessage(DialogType.Information, Lang.global_msgSuccess);

                    } catch (Exception ex) {
                        ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + ex.Message);
                    }
                }
            }
        }

        private async void DeleteAgentDoc(object bData) {
            var obj = bData as GetDocumentByRefRid_MDDResult;
            var rp = await __repository.SetDocumentAsync(new SetDocument_AgentRt() {
                pDocumentModel = new GetDocumentResult[] { new GetDocumentResult() { RowID = (long)obj.RowID, wStatus = (char)obj.wStatus } },
                bActionType = 'D',
                bMainCompNo = LoginInfo.wCompMainNo
            });
            if (rp.msg == "OK") {
                ShowMessage(DialogType.Information, Lang.global_msgDelSuccess);
                UcPagerVM.PageNum = 1;
            } else {
                ShowMessage(DialogType.Error, rp.msg);
            }
        }

        private void ChangNotInFileTypeLstToOther(List<GetDocumentByRefRid_MDDResult> pList) {
            foreach (GetDocumentByRefRid_MDDResult item in pList) {
                int _count = FileTypeLst.Options.Where(s => s.Key == item.wType).Count();
                if (_count == 0) {
                    item.wType = FileType.OTHER.ToString();
                }
            }
        }

        #endregion
    }
}
