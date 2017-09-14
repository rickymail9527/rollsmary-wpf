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
            set {
                Set(() => wExpiryDate, ref _wExpiryDate, value);
                RaisePropertyChanged("wExpiryDate");
            }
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
            set {
                Set(() => Persons, ref _persons, value);
                RaisePropertyChanged("Persons");
            }
        }

        private ObservableCollection<Option> _personTraveldType;
        public ObservableCollection<Option> PersonTraveldType {
            get { return this._personTraveldType; }
            set {
                Set(() => PersonTraveldType, ref _personTraveldType, value);
                RaisePropertyChanged("PersonTraveldType");
            }
        }

        private ObservableCollection<Option> _personTraveIssueAt;
        public ObservableCollection<Option> PersonTraveIssueAt {
            get { return this._personTraveIssueAt; }
            set {
                Set(() => PersonTraveIssueAt, ref _personTraveIssueAt, value);
                RaisePropertyChanged("PersonTraveIssueAt");
            }
        }

        private ObservableCollection<Option> _personTravelStatus;
        public ObservableCollection<Option> PersonTravelStatus {
            get { return this._personTravelStatus; }
            set {
                Set(() => PersonTravelStatus, ref _personTravelStatus, value);
                RaisePropertyChanged("PersonTravelStatus");
            }
        }

        private GetPersonTravelDocListResult _PersonTravelResultData;
        public GetPersonTravelDocListResult PersonTravelResultData {
            get { return _PersonTravelResultData; }
            set {
                Set(() => PersonTravelResultData, ref _PersonTravelResultData, value);
                RaisePropertyChanged("PersonTravelResultData");
            }
        }

        private bool __isClientSettingInfo;
        public bool IsClientSettingInfo {
            get { return __isClientSettingInfo; }
            set {
                Set(() => IsClientSettingInfo, ref __isClientSettingInfo, value);
                RaisePropertyChanged("IsClientSettingInfo");
            }
        }

        private bool __isVisible;
        public bool IsVisible {
            get { return __isVisible; }
            set {
                Set(() => IsVisible, ref __isVisible, value);
                RaisePropertyChanged("IsVisible");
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
            
            IsInitState = false;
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
                         wUpdDt = DateTime.Now,
                     });

                SetPersonTravelDocRt rt = new SetPersonTravelDocRt();
                rt.pLst = list.ToArray();
                rt.bActionType = ParamIn.bActionType.ToString().ToCharArray()[0];
                rt.bMainCompNo = LoginInfo.wCompMainNo;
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
                    PersonTravelResultData.wRefRID = (long)pRefId;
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
            PersonTravelResultData.wFileData = new System.Data.Linq.Binary(__fileData);
            PersonTravelResultData.wDocExt = FilePath.Substring(FilePath.IndexOf('.') + 1);
            try {
                var list = new List<GetDocumentResult>();

                list.Add(
                         new GetDocumentResult {
                             RowID = getPersonTravelDocResult.wRefRID,
                             wCageCodeIn = LoginInfo.wCageCodeIn,
                             wCompNo = LoginInfo.wCompMainNo,
                             wFileData = __fileData,
                             wDesc = "Image File",
                             wType = PersonTraveldType.Where(objTraveld => objTraveld.Key.ToLower().Equals(PersonTravelResultData.wIDType.ToLower())).FirstOrDefault().Title, //getPersonTravelDocResult.wDocumentName,
                             wDocExt = PersonTravelResultData.wDocExt,
                             wRefTable = "mPersonTravelDoc",
                             wRefRID = long.Parse(getPersonTravelDocResult.wAgentCodeIn),
                             wDocName = "Customer",
                             wCategory = "Customer",
                             wStatus = 'A',
                             wSysRemark = "Test",
                             //wUpdBy = (long)LoginInfo.wUserRid,
                             wUpdBy = base.UpdateUserRid ?? 0,
                             wUpdDt = DateTime.Now,
                         });

                var request = new SetDocumentRt();
                request.pByteFile = getPersonTravelDocResult.wFileData.ToArray();
                request.pDocumentModel = list.ToArray();
                request.bUsrId = LoginInfo.wUserId;
                request.bMainCompNo = LoginInfo.wCompMainNo;
                request.bActionType = 'I';

                var response = __repository.SetDocument(request);
                if (response.msg == "OK") {
                    if (response.wRecordCount > 0 && response.wLst != null && response.wLst.Length > 0) {
                        pRefId = response.wLst[0].RowID;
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

        private void LoadPerson() {
            ObservableCollection<Option> personTravePersons = new ObservableCollection<Option>();
            var request = new GetPersonRt {
                pwAgentCodeIn = null,
                pwCName = null,
                pwRole = null,
                pwStatus = null,
                pwLangCd = LoginInfo.wUsrSysLang
            };

            var response = __repository.GetPerson(request);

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
            set {
                Set(() => BaggageWeight, ref __baggageWeight, value);
                RaisePropertyChanged("BaggageWeight");
            }
        }

        private BitmapImage __image;
        public BitmapImage Image {
            get { return this.__image; }
            set {
                Set(() => Image, ref __image, value);
                RaisePropertyChanged("Image");
            }
        }

        private int __imageWidth;
        public int ImageWidth {
            get { return this.__imageWidth; }
            set {
                Set(() => ImageWidth, ref __imageWidth, value);
                RaisePropertyChanged("ImageWidth");
            }
        }

        private int __imageHeight;
        public int ImageHeight {
            get { return this.__imageHeight; }
            set {
                Set(() => ImageHeight, ref __imageHeight, value);
                RaisePropertyChanged("ImageHeight");
            }
        }

        private string __filePath;
        public string FilePath {
            get { return this.__filePath; }
            set {
                Set(() => FilePath, ref __filePath, value);
                RaisePropertyChanged("FilePath");
            }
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

        private string __accountNo;
        public string AccountNo {
            get { return this.__accountNo; }
            set {
                Set(() => AccountNo, ref __accountNo, value);
                RaisePropertyChanged("AccountNo");
            }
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
            }
        }
        private void AddFileData() {
            FilePath = "";
            __fileData = null;
            OpenFileDialog openFileDialog = new OpenFileDialog();
            openFileDialog.Filter = "All Files (*.*)|*.*| JPEG Files (*.jpeg)|*.jpeg|PNG Files (*.png)|*.png|JPG Files (*.jpg)|*.jpg|GIF Files (*.gif)|*.gif|PDF Files (*.pdf)|*.pdf|Doc Files (*.doc)|*.doc|Docx Files (*.docx)|*.docx";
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
                pAgentCodeIn = PersonTravelResultData.wAgentCodeIn
            };

            var response = __repository.GetDocumentByRowID(request);
            if (response.msg == "OK") {
                if (response.wRecordCount > 0) {
                    GetDocumentByRowIDResult[] _lst = response.wLst;
                    GetDocumentByRowID = response.wLst;
                    _lst.Select(x => x.wFileData).FirstOrDefault();
                    foreach (var result in _lst) {
                        __fileData = result.wFileData.ToArray();
                    }
                    try {
                        Image = new BitmapImage();
                        BitmapImage img = new BitmapImage();
                        MemoryStream ms = new MemoryStream(__fileData);
                        ms.Seek(0, SeekOrigin.Begin);
                        img.BeginInit();
                        img.StreamSource = ms;
                        img.EndInit();
                        Image = img;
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
