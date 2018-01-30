using CRM.Booking.BookingService;
using CRM.Booking.Service;
using CRM.Share.Global.Constants;
using CRM.Share.ViewModel;
using GalaSoft.MvvmLight.Command;
using Microsoft.Win32;
using RollsMary.Base.ViewModel;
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
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;
using System.Windows.Media.Imaging;

namespace CRM.Booking.ViewModel {
    /// <summary>
    /// CRM > 基本管理 > 證件簽發地管理
    /// </summary>
    public class PersonTravelDocDtlViewModel : ViewModelBase {
        private IBookingRepository __repository;
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (__ucUpdatedbyVM != null) {
                __ucUpdatedbyVM.PropertyChanged -= __ucUpdatedbyVM_PropertyChanged;
                __ucUpdatedbyVM.Cleanup();
            }
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PersonTravelDocDtlViewModel>(TypeKey);
            /**************************************************************/
        }

        private DateTime? _wExpiryDate;
        public DateTime? wExpiryDate {
            get { return this._wExpiryDate; }
            set { Set(() => wExpiryDate, ref _wExpiryDate, value); }
        }

        private UcUpdatedbyViewModel __ucUpdatedbyVM;
        public UcUpdatedbyViewModel UcUpdatedbyVM {
            get {
                //Load when using control
                if (__ucUpdatedbyVM == null) {
                    __ucUpdatedbyVM = new UcUpdatedbyViewModel();
                    __ucUpdatedbyVM.PropertyChanged += __ucUpdatedbyVM_PropertyChanged;
                }
                return __ucUpdatedbyVM;
            }
        }

        private void __ucUpdatedbyVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcUpdatedbyViewModel" + "_" + e.PropertyName);
        }

        private ObservableCollection<Option> _persons;
        public ObservableCollection<Option> Persons {
            get { return this._persons; }
            set { Set(() => Persons, ref _persons, value); }
        }

        private ObservableCollection<Option> _personTraveldType;
        public ObservableCollection<Option> PersonTraveldType {
            get { return this._personTraveldType; }
            set { Set(() => PersonTraveldType, ref _personTraveldType, value); }
        }

        private ObservableCollection<Option> _personTraveIssueAt;
        public ObservableCollection<Option> PersonTraveIssueAt {
            get { return this._personTraveIssueAt; }
            set { Set(() => PersonTraveIssueAt, ref _personTraveIssueAt, value); }
        }

        private ObservableCollection<Option> _personTravelStatus;
        public ObservableCollection<Option> PersonTravelStatus {
            get { return this._personTravelStatus; }
            set { Set(() => PersonTravelStatus, ref _personTravelStatus, value); }
        }

        private GetPersonTravelDocListResult _PersonTravelResultData;
        public GetPersonTravelDocListResult PersonTravelResultData {
            get { return _PersonTravelResultData; }
            set { Set(() => PersonTravelResultData, ref _PersonTravelResultData, value); }
        }

        private bool __isClientSettingInfo;
        public bool IsClientSettingInfo {
            get { return __isClientSettingInfo; }
            set { Set(() => IsClientSettingInfo, ref __isClientSettingInfo, value); }
        }

        private bool __isVisible;
        public bool IsVisible {
            get { return __isVisible; }
            set { Set(() => IsVisible, ref __isVisible, value); }
        }
        private Option __selectedIssueAt;
        public Option SelectedIssueAt {
            get { return this.__selectedIssueAt; }
            set {
                Set(() => SelectedIssueAt, ref __selectedIssueAt, value);
                if (PersonTravelResultData != null) {
                    PersonTravelResultData.wIssueAt = value != null ? value.Key : string.Empty;
                }
            }
        }

        public PersonTravelDocDtlViewModel(IBookingRepository pRepository) {
            __repository = pRepository;
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.PERSONTRAVELDOCDTL;
            ModuleTitle = "PERSONTRAVELDOCDTL";
            TitleName = Lang.typePERSONTRAVELDOCDTL_Core;
            IsClientSettingInfo = true;
            base.Set_ViewModel();
        }

        public override void Preload() {
            Set_CommandEnable(CommandLst.SearchCommand, false);
            //Set_CommandEnable(CommandLst.ResetCommand, true);
            Set_CommandEnable(CommandLst.AddCommand, false);
            Set_CommandEnable(CommandLst.DelCommand, false);
            //Set_CommandEnable(CommandLst.SaveCommand, true);

            PersonTravelResultData = (ParamIn.bData as GetPersonTravelDocListResult);
            if (PersonTravelResultData == null)
                PersonTravelResultData = new GetPersonTravelDocListResult();

            PersonTravelResultData.wStatus = (char)Status.Active;
            LoadPersonTravelData();
            LoadImage(PersonTravelResultData.RowID);
            if (ParamIn.bActionType.Equals(ActionType.UPDATE) && PersonTravelResultData != null) {
                wExpiryDate = PersonTravelResultData.wExpiryDate;
                if (PersonTraveIssueAt != null && PersonTraveIssueAt.Count > 0 && !string.IsNullOrEmpty(PersonTravelResultData.wIssueAt)) {
                    SelectedIssueAt = PersonTraveIssueAt.Where(obj => obj.Key == PersonTravelResultData.wIssueAt).FirstOrDefault();
                }
            }

            //IsInitState = false;
            base.Preload();
        }

        #region ResetCommand
        public override void Run_ResetCommand() {
            PersonTravelResultData = new GetPersonTravelDocListResult();
            base.Run_ResetCommand();
        }
        #endregion               

        #region SaveCommand
        public override bool Before_SaveCommand() {
            // 簽發地
            if (SelectedIssueAt == null) {
                if (!string.IsNullOrWhiteSpace(IssueAtName) && PersonTraveIssueAt != null && PersonTraveIssueAt.Count > 0) {
                    if (PersonTraveIssueAt.Where(obj => obj.Title == IssueAtName).ToList().Count == 0) {
                        IssueAtName = string.Empty;
                        ShowMessage(DialogType.Warning, Lang.msgPlaceOfIssueError);
                        return false;
                    } else {
                        SelectedIssueAt = PersonTraveIssueAt.Where(dl => dl.Title == IssueAtName).FirstOrDefault();
                    }
                } else if (!string.IsNullOrWhiteSpace(IssueAtName) && (PersonTraveIssueAt == null || PersonTraveIssueAt.Count == 0)) {
                    IssueAtName = string.Empty;
                    ShowMessage(DialogType.Warning, Lang.msgPlaceOfIssueError);
                    return false;
                }
            }
            if (PersonTravelResultData.wPersonRID.Equals(0)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wPersonTravelDoc, " " + Lang.wPerson)));
                return false;
            } else if (string.IsNullOrEmpty(PersonTravelResultData.wIDType) || PersonTravelResultData.wIDType.Trim() == "") {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wPersonTravelDoc, " " + Lang.wIDType)));
                return false;
            } else if (string.IsNullOrEmpty(PersonTravelResultData.wIDNo) || PersonTravelResultData.wIDNo.Trim() == "") {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wPersonTravelDoc, " " + Lang.wIDNo)));
                return false;
            } else if (PersonTravelResultData.wStatus == '\0') {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wPersonTravelDoc, " " + Lang.wStatus)));
                return false;
            }

            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            if (PersonTravelResultData != null) {
                if (Image != null) {
                    SetAndSaveDocumentDataInformation();
                    SetPersonTravelDoc();
                } else {
                    SetPersonTravelDoc();
                }
            }
            base.Run_SaveCommand();
        }

        #endregion

        private void SetPersonTravelDoc() {
            try {
                List<SetPersonTravelDocResult> list = new List<SetPersonTravelDocResult>();
                list.Add(
                     new SetPersonTravelDocResult {
                         RowID = PersonTravelResultData.RowID,
                         wPersonRID = PersonTravelResultData.wPersonRID,
                         wIDType = PersonTravelResultData.wIDType,
                         wIDNo = PersonTravelResultData.wIDNo,
                         wRefRID = PersonTravelResultData.wRefRID,
                         wIssueAt = PersonTravelResultData.wIssueAt,
                         wEnglishPinyin = string.IsNullOrEmpty(PersonTravelResultData.wEnglishPinyin) ? string.Empty : PersonTravelResultData.wEnglishPinyin,
                         wExpiryDate = wExpiryDate,
                         wRemark = PersonTravelResultData.wRemark,
                         wStatus = PersonTravelResultData.wStatus,
                         //wUpdBy = (long)LoginInfo.wUserRid,
                         wUpdBy = base.UpdateUserRid ?? 0,
                         wUpdDt = RollsMary.Share.Utils.Now,
                     });

                SetPersonTravelDocRt rt = new SetPersonTravelDocRt();
                rt.pLst = list.ToArray();
                rt.bActionType = ParamIn.bActionType.ToString().ToCharArray()[0];
                rt.bMainCompNo = LoginInfo.wCompMainNo;
                rt.bIp = LoginInfo.wCurrentIp;
                __repository.SetPersonTravelDoc(rt, ParamIn.bActionType);
                Run_CloseCommand(true);
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Person Travel", ParamIn.bActionType.ToString(), ex.Message));
            } finally {
                IsBusy = false;
            }
        }

        private void SetAndSaveDocumentDataInformation() {
            long? pRefId = null;
            if (Image != null) {
                if (PersonTravelResultData != null) {
                    SaveImageData(ref pRefId, PersonTravelResultData);
                    PersonTravelResultData.wRefRID = pRefId == null ? 0 : (long)pRefId;
                }
            } else {
                PersonTravelResultData.wRefRID = -1;
            }

        }

        private void SaveImageData(ref long? pRefId, GetPersonTravelDocListResult getPersonTravelDocResult) {
            if (getPersonTravelDocResult.wRefRID > 0) {
                pRefId = getPersonTravelDocResult.wRefRID;
                return;
            }
            PersonTravelResultData.wFileData = __fileData == null ? null : new System.Data.Linq.Binary(__fileData);
            PersonTravelResultData.wDocExt = FilePath == null ? null : FilePath.Substring(FilePath.IndexOf('.') + 1);
            try {
                if (SelectedImageList != null && SelectedImageList.Count() > 0)
                    foreach (var tempImage in SelectedImageList) {
                        if (tempImage.wRefRID == getPersonTravelDocResult.RowID && tempImage.RowID == 0) {//保存新增的图片                           
                            var list = new List<GetDocumentResult>();
                            list.Add(
                                     new GetDocumentResult {
                                         RowID = 0,// getPersonTravelDocResult.wRefRID,
                                         wCageCodeIn = LoginInfo.wCageCodeIn,
                                         wCompNo = LoginInfo.wCompMainNo,
                                         wFileData = tempImage.wFileData,
                                         wDesc = "Image File",
                                         wType = PersonTraveldType.Where(objTraveld => objTraveld.Key.ToLower().Equals(PersonTravelResultData.wIDType.ToLower())).FirstOrDefault().Title, //getPersonTravelDocResult.wDocumentName,
                                         wDocExt = tempImage.wDocExt,
                                         wRefTable = "mPersonTravelDoc",
                                         wRefRID = getPersonTravelDocResult.RowID, //long.Parse(getPersonTravelDocResult.wAgentCodeIn),
                                         wDocName = tempImage.wDocName,
                                         wCategory = "Customer",
                                         wStatus = 'A',
                                         wSysRemark = "Test",
                                         //wUpdBy = (long)LoginInfo.wUserRid,
                                         wUpdBy = base.UpdateUserRid ?? 0,
                                         wUpdDt = RollsMary.Share.Utils.Now,
                                     });

                            var request = new SetDocumentRt();
                            request.pByteFile = tempImage.wFileData.ToArray();
                            request.pDocumentModel = list.ToArray();
                            request.bUsrId = LoginInfo.wUserId;
                            request.bMainCompNo = LoginInfo.wCompMainNo;
                            request.bActionType = 'I';
                            request.bIp = LoginInfo.wCurrentIp;

                            var response = __repository.SetDocument(request);
                            pRefId = 0;
                            //if (response.msg == "OK") {
                            //    if (response.wRecordCount > 0 && response.wLst != null && response.wLst.Length > 0) {
                            //        pRefId = response.wLst[0].RowID;
                            //    }
                            //}
                        }
                    }

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "SaveImageData", ParamIn.bActionType.ToString(), ex.Message));
            }
        }

        char CurrentLineGrp {
            get { return Convert.ToChar(string.IsNullOrEmpty(LoginInfo.wLineGrp) ? " " : LoginInfo.wLineGrp); }
        }

        private void LoadPersonTravelData() {
            IsBusy = true;

            try {
                LoadPerson();

                PersonTraveldType = Helper.Utils.GetLookupList("ID_TYPE");
                PersonTraveIssueAt = new ObservableCollection<Option>(Helper.Utils.GetLookupList("ID_ISSUE_PLACE", false).OrderBy(i => i.Title));
                //PersonTraveIssueAt = temppersonTraveIssueAt;

                ObservableCollection<Option> personTravelStatus = new ObservableCollection<Option>();
                foreach (Option result in CRMStatusOptionLst.Options)
                    personTravelStatus.Add(new Option { Title = result.Title, Key = result.Key.ToString() });
                PersonTravelStatus = personTravelStatus;
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private async void LoadPerson() {
            ObservableCollection<Option> personTravePersons = new ObservableCollection<Option>();
            var request = new GetPersonRt {
                pwAgentCodeIn = null,
                pwCName = null,
                pwRole = null,
                pwStatus = null,
                pwLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            var response = await __repository.GetPersonAsync(request);

            if (response.msg.Equals("OK") && response.wRecordCount > 0) {
                foreach (var item in response.wLst)
                    personTravePersons.Add(new Option { Title = item.wCName, Key = item.RowID.ToString() });
            }
            Persons = personTravePersons;
        }

        #region Image Data binding and Functions

        #region Add Image
        private Byte[] __fileData;

        private Nullable<int> __baggageWeight = null;
        public Nullable<int> BaggageWeight {
            get { return this.__baggageWeight; }
            set { Set(() => BaggageWeight, ref __baggageWeight, value); }
        }

        private BitmapImage __image;
        public BitmapImage Image {
            get { return this.__image; }
            set { Set(() => Image, ref __image, value); }
        }

        private ObservableCollection<CRM.Share.Model.ImageExtension> __selectedImageList = new ObservableCollection<CRM.Share.Model.ImageExtension>();
        public ObservableCollection<CRM.Share.Model.ImageExtension> SelectedImageList {
            get { return this.__selectedImageList; }
            set {
                Set(() => SelectedImageList, ref __selectedImageList, value);
                RaisePropertyChanged("Image");
            }
        }

        private int __imageWidth;
        public int ImageWidth {
            get { return this.__imageWidth; }
            set { Set(() => ImageWidth, ref __imageWidth, value); }
        }

        private int __imageHeight;
        public int ImageHeight {
            get { return this.__imageHeight; }
            set { Set(() => ImageHeight, ref __imageHeight, value); }
        }

        private string __filePath;
        public string FilePath {
            get { return this.__filePath; }
            set { Set(() => FilePath, ref __filePath, value); }
        }

        private ICommand __addFile;
        public ICommand AddFile {
            get {
                if (__addFile == null) {
                    __addFile = new RelayCommand(() => AddFileData());
                }
                return __addFile;
            }
        }

        private ICommand __deleteVisaImageCmomand;
        public ICommand DeleteVisaImageCmomand {
            get {
                return __deleteVisaImageCmomand ?? (__deleteVisaImageCmomand = new RelayCommand<CRM.Share.Model.ImageExtension>((param) => DeleteFileData(param)));
            }
        }

        private ICommand __viewImage;
        public ICommand ViewImageCmd {
            get {
                if (__viewImage == null) {
                    __viewImage = new RelayCommand<object>((param) => ViewImage(param));
                }
                return __viewImage;
            }
        }

        private void ViewImage(object pRecord) {
            CRM.Share.Model.ImageExtension _imageDetails = pRecord as CRM.Share.Model.ImageExtension;

            ExportFileType exportFileType;
            switch (_imageDetails.wDocExt) {
                case "pdf":
                    exportFileType = ExportFileType.PDF;
                    break;

                case "doc":
                    exportFileType = ExportFileType.DOC;
                    break;

                case "docx":
                    exportFileType = ExportFileType.DOCX;
                    break;

                default:
                    exportFileType = ExportFileType.OTHER;
                    break;
            }

            Open_Files(_imageDetails.wFileData.ToArray(), string.Empty, exportFileType);
        }


        private void DeleteFileData(CRM.Share.Model.ImageExtension param) {
            try {
                if (MessageBox.Show(Lang.msgAskConfirmDelFile, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                    __fileData = null;
                    Image = null;
                    ImageHeight = 0;
                    ImageWidth = 0;
                    SetDocumentRt rt = new SetDocumentRt();
                    List<GetDocumentResult> GetDocumentResultList = new List<GetDocumentResult>();
                    GetDocumentResultList.Add(new GetDocumentResult {
                        RowID = param.RowID, //PersonTravelResultData.wRefRID,
                        wCageCodeIn = LoginInfo.wCageCodeIn,
                        wCompNo = LoginInfo.wCompMainNo,
                        wFileData = null,
                        wDesc = "Image File",
                        wType = PersonTravelResultData.wIDType ?? "", //getPersonTravelDocResult.wDocumentName,
                        wDocExt = string.Empty,
                        wRefTable = "mPersonTravelDoc",
                        wDocName = string.Empty,
                        wCategory = "Customer",
                        wStatus = 'T',
                        wUpdBy = base.UpdateUserRid ?? 0,
                        wUpdDt = RollsMary.Share.Utils.Now,
                    });
                    rt.pDocumentModel = GetDocumentResultList.ToArray();
                    rt.bUsrId = LoginInfo.wUserId;
                    rt.bMainCompNo = LoginInfo.wCompMainNo;
                    rt.bActionType = 'D';
                    rt.bIp = LoginInfo.wCurrentIp;
                    var rp = __repository.SetDocument(rt);
                    if (rp.msg.Equals("OK"))
                        SelectedImageList.Remove(param);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "SaveFileData", ParamIn.bActionType.ToString(), ex.Message));
            }
        }


        private string __accountNo;
        public string AccountNo {
            get { return this.__accountNo; }
            set { Set(() => AccountNo, ref __accountNo, value); }
        }
        private string __issueAtName;
        public string IssueAtName {
            get { return this.__issueAtName; }
            set { Set(() => IssueAtName, ref __issueAtName, value); }
        }

        public void DropBox_DragOver(object sender, DragEventArgs e) {
            if (e.Data.GetDataPresent(DataFormats.FileDrop)) {
                e.Effects = DragDropEffects.Copy;
            } else {
                e.Effects = DragDropEffects.None;
            }
        }

        public void DropBox_Drop(object sender, DragEventArgs e) {
            if (e.Data.GetDataPresent(DataFormats.FileDrop)) {
                string[] files = (string[])e.Data.GetData(DataFormats.FileDrop);

                foreach (string filePath in files) {
                    RenderImageFromPath(filePath);
                    break;
                }
            }
        }

        private void RenderImageFromPath(string filePath) {
            FilePath = filePath;
            string extension = Path.GetExtension(FilePath).ToLower();
            string wDocName = Path.GetFileNameWithoutExtension(FilePath);
            if (FilePath.Trim().Length > 0) {
                MemoryStream ms = new MemoryStream();
                __fileData = File.ReadAllBytes(FilePath);
                BitmapImage img = new BitmapImage();
                var fileTypeimage = new Image();
                if (extension == ".jpeg" || extension == ".png" || extension == ".jpg" || extension == ".gif") {
                    ms = new MemoryStream(__fileData);
                    ms.Seek(0, SeekOrigin.Begin);
                    img.BeginInit();
                    img.StreamSource = ms;
                    img.EndInit();
                    Image = img;
                    ImageHeight = 300;
                    ImageWidth = 400;
                } else if (extension == ".pdf") {
                    fileTypeimage = new Image {
                        Source = new BitmapImage(
                        new Uri(
                        "pack://application:,,,/RollsMary.Share;Component/Resources/Images/FileFormatPdf.png"))
                    };
                    img = fileTypeimage.Source as BitmapImage;
                    Image = img;
                    ImageHeight = 100;
                    ImageWidth = 100;
                } else if (extension == ".doc" || extension == ".docx") {
                    fileTypeimage = new Image {
                        Source = new BitmapImage(
                       new Uri(
                       "pack://application:,,,/RollsMary.Share;Component/Resources/Images/FileFormatDoc.png"))
                    };
                    img = fileTypeimage.Source as BitmapImage;
                    Image = img;
                    ImageHeight = 100;
                    ImageWidth = 100;
                }
                string[] _exts = FilePath.Split('.');
                if (_exts != null)
                    PersonTravelResultData.wDocExt = _exts[_exts.Length - 1];
                SelectedImageList.Add(new CRM.Share.Model.ImageExtension(0, PersonTravelResultData.RowID, Image, _exts[_exts.Length - 1], __fileData, wDocName));
            }
        }
        private void AddFileData() {
            if (PersonTravelResultData.RowID <= 0) {
                ShowMessage(DialogType.Caution, string.Format(Lang.msg_PersonTravelDoclistFisrtSave, string.Concat(Lang.wPersonTravelDoc, " " + Lang.wPerson)));
                return;
            }
            FilePath = "";
            __fileData = null;
            OpenFileDialog openFileDialog = new OpenFileDialog();
            openFileDialog.Filter = "Image Files(*.jpeg,*.png,*.jpg,*.gif)|*.jpeg;*.png;*.jpg;*.gif|PDF Files (*.pdf)|*.pdf|Doc Files(*.doc,*.docx)|*.doc;*.docx";
            if (openFileDialog.ShowDialog() == true) {
                RenderImageFromPath(openFileDialog.FileName);
            }
        }
        #endregion

        #region Load Image
        public GetDocumentByRowIDResult[] GetDocumentByRowID = null;

        public void LoadImage(long RefID) {
            var request = new GetDocumentByRowIDRt() {
                pRowID = RefID,
                pAgentCodeIn = PersonTravelResultData.wAgentCodeIn,
                bIp = LoginInfo.wCurrentIp
            };

            var response = __repository.GetDocumentByRowID(request);
            if (response.msg == "OK") {
                if (response.wRecordCount > 0) {
                    try {
                        GetDocumentByRowIDResult[] _lst = response.wLst;
                        foreach (var pLst in _lst) {
                            __fileData = pLst.wFileData.ToArray();
                            //GetDocumentByRowID = response.wLst;
                            if (pLst.wDocExt != "pdf" && pLst.wDocExt != "doc" && pLst.wDocExt != "docx") {
                                Image = new BitmapImage();
                                BitmapImage img = new BitmapImage();
                                MemoryStream ms = new MemoryStream(__fileData.ToArray());
                                ms.Seek(0, SeekOrigin.Begin);
                                img.BeginInit();
                                img.StreamSource = ms;
                                img.EndInit();
                                Image = img;
                            } else if (pLst.wDocExt == "pdf") {
                                Image fileTypeimage = new Image {
                                    Source = new BitmapImage(
                                    new Uri(
                                    "pack://application:,,,/RollsMary.Share;Component/Resources/Images/FileFormatPdf.png"))
                                };
                                BitmapImage img = fileTypeimage.Source as BitmapImage;
                                Image = img;
                            } else if (pLst.wDocExt == "doc" || pLst.wDocExt == "docx") {
                                Image fileTypeimage = new Image {
                                    Source = new BitmapImage(
                                   new Uri(
                                   "pack://application:,,,/RollsMary.Share;Component/Resources/Images/FileFormatDoc.png"))
                                };
                                BitmapImage img = fileTypeimage.Source as BitmapImage;
                                Image = img;
                            }
                            SelectedImageList.Add(new CRM.Share.Model.ImageExtension(pLst.RowID, RefID, Image, pLst.wDocExt, __fileData, pLst.wDocName));
                        }
                    } catch (Exception ex) {

                        ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "LoadImage ", ParamIn.bActionType.ToString(), ex.Message));
                    }
                }
            }
        }


        #endregion

        #endregion
    }

}
