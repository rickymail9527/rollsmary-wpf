using GalaSoft.MvvmLight.Command;
using Microsoft.Win32;
using RollsMary.Base.Model;
using RollsMary.Base.View.Popup;
using RollsMary.CreditControl.CreditControlService;
using RollsMary.CreditControl.Model;
using RollsMary.CreditControl.Service;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.ObjectModel;
using System.IO;
using System.Windows.Input;

namespace RollsMary.CreditControl.ViewModel {
    public class CCAgentAssetsRecordViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<CCAgentAssetsRecordViewModel>(TypeKey);
        }

        private CreditControlRepository _repository = new CreditControlRepository();

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.CREDITCONTROL_DOC;
            ModuleTitle = Lang.txtAssetsRecord;

            TitleName = Lang.txtAssetsRecord;
            base.Set_ViewModel();
        }

        public override void Preload() {
            Load_Document(ParamIn.bAgentCodeIn, ((AgentCreditControlModel)ParamIn).pIncludeSubsidiary);
            base.Preload();
        }

        #region Command

        private ICommand _editDocGrid;
        public ICommand editDocGrid {
            get {
                if (_editDocGrid == null) {
                    _editDocGrid = new RelayCommand<object>((param) => EditDocData(param));
                }
                return _editDocGrid;
            }
        }

        private ICommand _downloadDocGrid;
        public ICommand downloadDocGrid {
            get {
                if (_downloadDocGrid == null) {
                    _downloadDocGrid = new RelayCommand<object>((param) => DownloadDocFile(param));
                }
                return _downloadDocGrid;
            }
        }

        #endregion

        #region Data Binding

        //<!--資產-->
        private ObservableCollection<GetCreditControlAgentDocumentResult> _DocumentData;
        public ObservableCollection<GetCreditControlAgentDocumentResult> DocumentData { get { return _DocumentData; } set { Set(() => DocumentData, ref _DocumentData, value); } }


        #endregion

        #region Function

        private async void Load_Document(string pAgentCodeIn, char pIncludeSubsidiary) {
            IsBusy = true;
            try {
                GetCreditControlAgentDocumentRp _u = await _repository.GetCreditControlAgentDocumentAsync(new GetCreditControlAgentDocumentRt() { pAgentCodeIn = pAgentCodeIn, pIncludeSubsidiary = pIncludeSubsidiary, bPageNum = 1, bPageSize = 99999 });

                if (_u.wRecordCount > 0) {
                    DocumentData = new ObservableCollection<GetCreditControlAgentDocumentResult>(_u.wLst);
                } else {
                    DocumentData = null;
                }
            } finally {
                IsBusy = false;
            }
        }

        private void EditDocData(object pRecord) {
            GetCreditControlAgentDocumentResult selectedItem = (GetCreditControlAgentDocumentResult)pRecord;
            CreatePopup(typeof(PopupUploadFileView), "CCAsset_PopupUploadFileView", new UploadFileModel() {
                wRefRID = ParamIn.bAgentCodeIn,
                wDesc = selectedItem.wDesc,
                wFile = selectedItem.wDocName + "." + selectedItem.wDocExt,
                RowID = selectedItem.RowID,
                wStatus = selectedItem.wStatus,
                wCategory = FileCategory.AGENT.ToString(),
                wType = selectedItem.wType,
                pShowType = (FileType.CC_DOC | FileType.ASSET | FileType.CONTRACT | FileType.RECORD),
                wFileName = selectedItem.wDocName,
                wFileExt = selectedItem.wDocExt,
                wByteFile = selectedItem.wFileData.Bytes,
                wRefTable = "mAgent"
            }, true, ActionType.EDIT);
        }

        private void DownloadDocFile(object pRecord) {
            GetCreditControlAgentDocumentResult selectedItem = (GetCreditControlAgentDocumentResult)pRecord;
            byte[] _byteFile = Download(selectedItem.wRefRID.ToString(), (long)selectedItem.RowID);

            Stream stream = new MemoryStream(_byteFile);

            SaveFileDialog file = new SaveFileDialog();
            file.ShowDialog();

            if (file.FileName != "") {
                File.WriteAllBytes(file.FileName + "." + selectedItem.wDocExt, _byteFile);
            }
        }

        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            switch (pFunctionCd) {
                case "POPUPUPLOADFILE":
                    if (pRtnType == PopupResultType.Success) {
                        Load_Document(ParamIn.bAgentCodeIn, ((AgentCreditControlModel)ParamIn).pIncludeSubsidiary);
                    }
                    break;
            }

            base.OnChild_Closed(pFunctionCd, pRtnType, pRtn);
        }

        #endregion


    }

}