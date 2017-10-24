using CRM.Share.Service;
using CRM.Share.ShareService;
using GalaSoft.MvvmLight.Command;
using Microsoft.Win32;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.ComponentModel;
using System.IO;
using System.Windows;
using System.Windows.Input;

namespace CRM.Share.ViewModel.UserControls {

    /// <summary>
    /// CRM > UcDocumentLstViewModel
    /// </summary>
    public class UcDocumentLstViewModel : ViewModelBase {

        public override void Cleanup() {
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcDocumentLstViewModel>(TypeKey);
            /**************************************************************/
        }

        private IShareRepository __repository;

        public UcDocumentLstViewModel(IShareRepository pRepository) {
            __repository = pRepository;
        }

        #region private properties

        private GetDocumentByRefTable_ShareRt __getDocumentByRefTableRt;

        public GetDocumentByRefTable_ShareRt GetDocumentByRefTableRt {
            get {
                if (__getDocumentByRefTableRt == null) {
                    __getDocumentByRefTableRt = new GetDocumentByRefTable_ShareRt();
                    __getDocumentByRefTableRt.PropertyChanged += __getDocumentByRefTable_ShareRt_PropertyChanged;
                }
                return __getDocumentByRefTableRt;
            }
        }

        private void __getDocumentByRefTable_ShareRt_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "pRefRID":
                case "pRefTable":
                    if (GetDocumentByRefTableRt.pRefRID > 0 && !string.IsNullOrEmpty(GetDocumentByRefTableRt.pRefTable))
                        LoadDocumentData();
                    break;
            }
        }

        private ObservableCollection<GetDocumentByRefTable_ShareResult> __DocumentLstResultData;

        public ObservableCollection<GetDocumentByRefTable_ShareResult> DocumentLstResultData {
            get { return this.__DocumentLstResultData; }
            set { Set(() => DocumentLstResultData, ref __DocumentLstResultData, value); }
        }

        #endregion private properties

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.CRM_UCTASKSHEETLST;
            base.TitleName = Lang.typeCRM_UCTASKSHEETLST_Core;
            //@@ModuleTitle = this.TitleName;
            base.Set_ViewModel();
        }

        public override void Preload() {
            //Set_CommandEnable(CommandLst.SearchCommand, false);
            //Set_CommandEnable(CommandLst.ResetCommand, true);
            //Set_CommandEnable(CommandLst.AddCommand, false);
            //Set_CommandEnable(CommandLst.DelCommand, false);
            //Set_CommandEnable(CommandLst.SaveCommand, false);
            base.Preload();
        }

        #region Command

        #region New Document

        private ICommand __newDocumentCmd;

        public ICommand AddDocumentCmd {
            get {
                if (__newDocumentCmd == null) {
                    __newDocumentCmd = new RelayCommand(() => NewDocumentDtl());
                }
                return __newDocumentCmd;
            }
        }

        private void NewDocumentDtl() {
            //ModelBase _param = new ModelBase() { bData = new PopupUploadFileView(), bActionType = ActionType.INSERT, bFunctionCd = FunctionCd };
            //_param.bPageActionType = "PopupUploadFile";
            //_param.bData = ContactTranResultData;
            //_param.bRowID = ContactTranResultData.RowID;
            //_param.bRefNo = ContactTranResultData.wRefNo;
            //CreatePopup(typeof(PopupUploadFileView), "", _param, true, ActionType.INSERT);
            if (GetDocumentByRefTableRt.pRefRID < 1) {
                ShowMessage(DialogType.Information, Lang.global_SaveBookingDetailsFirst);
                return;
            }
            CreatePopup("CRM.Share.dll",
                                  "CRM.Share.View.Popup.PopupUploadFileView",
                                  "",
                                  new UploadFileModel() {
                                      wRefRID = GetDocumentByRefTableRt.pRefRID.ToString()//ContactTranResultData.RowID.ToString()
                                      ,
                                      wRefTable = string.IsNullOrEmpty(GetDocumentByRefTableRt.pRefTable) ? "eBooking" : GetDocumentByRefTableRt.pRefTable,
                                      wType = "PHOTO",
                                      wCategory = "Customer",
                                      pShowType = FileType.PHOTO | FileType.PASSPORT | FileType.ID | FileType.VISA | FileType.APPLICATION | FileType.APPLICATION | FileType.SIGNATURE | FileType.DOC | FileType.ASSET | FileType.OTHER
                                  },
                                  true,
                                  ActionType.INSERT);
            LoadDocumentData();
        }

        #endregion New Document

        #region Edit Document

        private ICommand __editDocumentCmd;

        public ICommand EditDocumentCmd {
            get {
                if (__editDocumentCmd == null) {
                    __editDocumentCmd = new RelayCommand<object>((param) => EditDocumentData(param));
                }
                return __editDocumentCmd;
            }
        }

        private void EditDocumentData(object pRecord) {
            GetDocumentByRefTable_ShareResult _rec = pRecord as GetDocumentByRefTable_ShareResult;
            ModelBase _param = new ModelBase() { bData = _rec, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.CRM_CONTACTTRANUSRDTL, bRowID = (pRecord as GetDocumentByRefTable_ShareResult).RowID };
            GetDocumentByRefTableRt.pRefRID = _rec.wRefRID;
            UploadFileModel model = new UploadFileModel();
            model.wFile = _rec.wDocName + "." + _rec.wDocExt;
            model.wRefRID = _rec.wRefRID.ToString();
            model.wDesc = _rec.wDesc;
            model.wCategory = _rec.wCategory;
            model.RowID = _rec.RowID;
            model.wStatus = _rec.wStatus;
            model.wType = _rec.wType;
            model.wFileName = _rec.wDocName;
            model.wFileExt = _rec.wDocExt;
            model.wRefTable = _rec.wRefTable;
            model.pShowType = FileType.PHOTO | FileType.PASSPORT | FileType.ID | FileType.VISA | FileType.APPLICATION | FileType.APPLICATION | FileType.SIGNATURE | FileType.DOC | FileType.ASSET | FileType.OTHER;
            CreatePopup("CRM.Share.dll", "CRM.Share.View.Popup.PopupUploadFileView", "", model, true, ActionType.EDIT);
            //CreatePopup(typeof(PopupUploadFileView), "", _param, true, _param.bActionType);
            LoadDocumentData();
        }

        #endregion Edit Document

        #region Delete Document

        private ICommand __deleteDocumentCmd;

        public ICommand DeleteDocumentCmd {
            get {
                if (__deleteDocumentCmd == null) {
                    __deleteDocumentCmd = new RelayCommand<object>((param) => DeleteDocumentData(param));
                }
                return __deleteDocumentCmd;
            }
        }

        private void DeleteDocumentData(object pRecord) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                GetDocumentByRefTable_ShareResult _rec = pRecord as GetDocumentByRefTable_ShareResult;
                Check_ActionCodeProcess("DELETE", new ModelBase {
                    bActionType = ActionType.DELETE,
                    bRowID = _rec.RowID,
                    bData = _rec
                }, ViewModelCode.POPUPUPLOADFILE);
            }
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            OnDeleteData(pParam.bRowID);
        }

        private async void OnDeleteData(long pRowID) {
            IsBusy = true;
            try {
                List<GetDocumentByRowID_ShareResult> agentDocLst = new List<GetDocumentByRowID_ShareResult>();
                agentDocLst.Add(new GetDocumentByRowID_ShareResult() {
                    RowID = pRowID,
                    wCageCodeIn = LoginInfo.wCageCodeIn,
                    wCompNo = LoginInfo.wCompNo,
                    wRefTable = "",
                    wRefRID = 0,//Convert.ToInt64(UcAgentVM.wAgentCodeIn),
                    wStatus = ' ',
                    wType = "",//FileType.DOC.ToString(),
                    wUpdDt = DateTime.UtcNow.AddHours(8),
                    wCategory = "",
                    wDesc = "",
                    wDocExt = "",
                    wDocName = "",
                    wUpdBy = base.UpdateUserRid ?? 0,
                    wSysRemark = LoginInfo.wCompNo.ToString()
                });
                SetDocument_ShareRp _rtn = new SetDocument_ShareRp();
                SetDocument_ShareRt rt = new SetDocument_ShareRt() {
                    bActionType = 'D',
                    pDocumentModel = agentDocLst.ToArray(),
                    bMainCompNo = LoginInfo.wCompMainNo
                };
                _rtn = await __repository.SetDocumentAsync(rt);

                if (_rtn.ErrCode == 0) {
                    ShowMessage(DialogType.Information, Lang.global_msgDelSuccess);
                    LoadDocumentData();
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgDelFail + "\n" + _rtn.msg);
                }
            } finally {
                IsBusy = false;
            }
        }

        #endregion Delete Document

        #region Download Document

        private ICommand _downloadDocumentCmd;

        public ICommand DownloadDocumentCmd {
            get {
                if (_downloadDocumentCmd == null) {
                    _downloadDocumentCmd = new RelayCommand<object>((param) => OnDownloadDocumentCmd(param));
                }
                return _downloadDocumentCmd;
            }
        }

        private void OnDownloadDocumentCmd(object pRecord) {
            ShareService.GetDocumentByRefTable_ShareResult _rec = pRecord as ShareService.GetDocumentByRefTable_ShareResult;
            var dialog = new SaveFileDialog {
                DefaultExt = "." + _rec.wDocExt,
                Filter = "JPG Images|*.jpg|Png Image (.png)|*.png|text file (.txt)|*.txt ",
                FilterIndex = 1,
                FileName = _rec.wDocName //默认文件名
            };
            if (dialog.ShowDialog() ?? false) {
                //WriteableBitmap _wb = new WriteableBitmap((grdImage.Background as ImageBrush).ImageSource as BitmapSource);
                MemoryStream _ms = new MemoryStream(_rec.wFileData.ToArray());
                //WriteableBitmap _wb = PictureDecoder.DecodeJpeg(stream);
                //MemoryStream _ms = Share.Utils.JpgEncode(_wb, 100);
                //var bytes = AcsUtils.ToByteArray(new WriteableBitmap(img.Source as BitmapSource));
                using (var stream = dialog.OpenFile()) {
                    var writer = new BinaryWriter(stream);
                    writer.Write(_ms.ToArray());
                }
            }
        }

        #endregion Download Document

        #endregion Command

        #region function

        private void LoadDocumentData() {
            try {
                GetDocumentByRefTable_ShareRt _rt = new GetDocumentByRefTable_ShareRt() {
                    pRefRID = GetDocumentByRefTableRt.pRefRID,//(ParamIn.bData as GetContactTranLstResult).RowID,
                    pRefTable = string.IsNullOrEmpty(GetDocumentByRefTableRt.pRefTable) ? "eBooking" : GetDocumentByRefTableRt.pRefTable,//"eBooking",
                    pType = "",
                    bPageSize = 99999,
                    bPageNum = 1
                };
                GetDocumentByRefTable_ShareRp _u = __repository.GetDocumentByRefTable(_rt);
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        GetDocumentByRefTable_ShareResult[] _lst = _u.pLst;
                        DocumentLstResultData = new ObservableCollection<GetDocumentByRefTable_ShareResult>(_lst);
                    } else {
                        if (DocumentLstResultData != null)
                            DocumentLstResultData.Clear();
                        //ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    //ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            }
        }

        #endregion function
    }
}