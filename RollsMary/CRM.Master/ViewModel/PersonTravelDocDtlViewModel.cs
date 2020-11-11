using CRM.Master.MasterService;
using CRM.Master.Service;
using CRM.Share.Global.Constants;
using CRM.Share.Model;
using CRM.Share.ViewModel;
using GalaSoft.MvvmLight.Command;
using Microsoft.Expression.Interactivity.Layout;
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
using System.Windows.Interactivity;
using System.Windows.Media;
using System.Windows.Media.Imaging;

namespace CRM.Master.ViewModel {
    /// <summary>
    /// CRM > 基本管理 > 證件簽發地管理
    /// </summary>
    public class PersonTravelDocDtlViewModel : ViewModelBase {
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (__ucUpdatedbyVM != null) {
                __ucUpdatedbyVM.Cleanup();
            }
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PersonTravelDocDtlViewModel>(TypeKey);
            /**************************************************************/
        }

        #region private properties
        private IMasterRepository _repository;
        private GetPersonTravelDoc_MasterResult _oldPersonTravelDocResult;
        #endregion private properties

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
                }
                return __ucUpdatedbyVM;
            }
        }

        //private ObservableCollection<Option> _persons;
        //public ObservableCollection<Option> Persons {
        //    get { return this._persons; }
        //    set {
        //        Set(() => Persons, ref _persons, value);
        //        RaisePropertyChanged("Persons");
        //    }
        //}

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

        private GetPersonTravelDoc_MasterResult _PersonTravelResultData;
        public GetPersonTravelDoc_MasterResult PersonTravelResultData {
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

        private bool __isActive;
        public bool IsActive {
            get { return __isActive; }
            set {
                Set(() => IsActive, ref __isActive, value);
                RaisePropertyChanged("IsActive");
            }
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

        public PersonTravelDocDtlViewModel(IMasterRepository pRepository) {
            _repository = pRepository;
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
            SelectedImageList = new ObservableCollection<ImageExtension>();
            Set_CommandEnable(CommandLst.SearchCommand, false);
            //Set_CommandEnable(CommandLst.ResetCommand, true);
            Set_CommandEnable(CommandLst.AddCommand, false);
            Set_CommandEnable(CommandLst.DelCommand, false);
            //Set_CommandEnable(CommandLst.SaveCommand, true);

            if (((ParamIn.bPageActionType != null) && (ParamIn.bPageActionType.ToString() == "ClientSettingPageGridList")) || (ParamIn.bType != null && ParamIn.bType == "PersonTravelDoc")) {
                IsClientSettingInfo = true;
                IsVisible = false;
            } else {
                IsClientSettingInfo = false;
                IsVisible = true;
            }

            if (ParamIn.bType != null && ParamIn.bType == "PersonTravelDoc" && ParamIn.bPageActionType != null && ParamIn.bPageActionType.ToString() != "ClientSettingPageGridList") {
                SelectedImageList = new ObservableCollection<ImageExtension>((List<ImageExtension>)ParamIn.bPageActionType);
            }

            IsActive = true;
            _oldPersonTravelDocResult = new GetPersonTravelDoc_MasterResult();
            PersonTravelResultData = new GetPersonTravelDoc_MasterResult();
            PersonTravelResultData.wStatus = (char)Status.Active;
            _oldPersonTravelDocResult.wStatus = (char)Status.Active;
            GetPersonTravelDoc_MasterResult _personTravelDocResult = ParamIn.bData as GetPersonTravelDoc_MasterResult;
            if (_personTravelDocResult != null) {
                PersonTravelResultData.wCName = _personTravelDocResult.wCName;
                PersonTravelResultData.wEName = _personTravelDocResult.wEName;
                _oldPersonTravelDocResult.wCName = _personTravelDocResult.wCName;
                _oldPersonTravelDocResult.wEName = _personTravelDocResult.wEName;
                PersonTravelResultData.wRefRID = _personTravelDocResult.wRefRID;
            }
            IsImageAvailable = false;
            if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                if (_personTravelDocResult != null) {
                    if (_personTravelDocResult.wStatus.Equals((char)Status.Terminate)) {
                        IsActive = false;
                        Set_CommandEnable(CommandLst.SaveCommand, false);
                        Set_CommandEnable(CommandLst.ResetCommand, false);
                    }
                    PersonTravelResultData.RowID = _personTravelDocResult.RowID;
                    PersonTravelResultData.wPersonRID = _personTravelDocResult.wPersonRID;
                    PersonTravelResultData.wIDType = _personTravelDocResult.wIDType;
                    PersonTravelResultData.wIDNo = _personTravelDocResult.wIDNo;
                    PersonTravelResultData.wEnglishPinyin = _personTravelDocResult.wEnglishPinyin;
                    PersonTravelResultData.wIssueAt = _personTravelDocResult.wIssueAt;
                    //PersonTravelResultData.wExpiryDate = _personTravelDocResult.wExpiryDate;
                    wExpiryDate = _personTravelDocResult.wExpiryDate;
                    PersonTravelResultData.wRemark = _personTravelDocResult.wRemark;
                    PersonTravelResultData.wStatus = _personTravelDocResult.wStatus;
                    PersonTravelResultData.wFileData = _personTravelDocResult.wFileData;
                    PersonTravelResultData.wDocExt = _personTravelDocResult.wDocExt;
                    PersonTravelResultData.wRefRID = _personTravelDocResult.wRefRID;
                    PersonTravelResultData.wAgentCodeIn = _personTravelDocResult.wAgentCodeIn;

                    GetPersonTravelDoc_MasterResult temp = new GetPersonTravelDoc_MasterResult();
                    RollsMary.Share.Utils.CopyClassProperties(PersonTravelResultData, ref temp);
                    _oldPersonTravelDocResult = temp;
                    if (SelectedImageList.Count <= 0) {
                        //IsImageAvailableToShow = false;
                        LoadImage(PersonTravelResultData.RowID);
                    }
                    UcUpdatedbyVM.wUpdByCName = _personTravelDocResult.wUpdByCName;
                    UcUpdatedbyVM.wUpdDt = _personTravelDocResult.wUpdDt;
                    UcUpdatedbyVM.wCreateDate = _personTravelDocResult.wCrtDt;
                    UcUpdatedbyVM.wCreatedByCName = _personTravelDocResult.wCreatedByCName;

                    UcUpdatedbyVM.IsShow = true;
                }
            }

            LoadPersonTravelData();
            if (ParamIn.bActionType.Equals(ActionType.UPDATE) && PersonTravelResultData != null) {
                if (PersonTraveIssueAt != null && PersonTraveIssueAt.Count > 0 && !string.IsNullOrEmpty(PersonTravelResultData.wIssueAt)) {
                    SelectedIssueAt = PersonTraveIssueAt.Where(obj => obj.Key == PersonTravelResultData.wIssueAt).FirstOrDefault();
                }
            }

            base.Preload();
        }

        #region Command

        #region ResetCommand
        public override void Run_ResetCommand() {
            PersonTravelResultData = new GetPersonTravelDoc_MasterResult();
            base.Run_ResetCommand();
        }
        #endregion

        #region SaveCommand
        public override bool Before_SaveCommand() {
            //簽發地
            if (SelectedIssueAt == null) {
                if (!string.IsNullOrWhiteSpace(IssueAtName) && PersonTraveIssueAt != null && PersonTraveIssueAt.Count > 0) {
                    if (PersonTraveIssueAt.Where(obj => obj.Title == IssueAtName).ToList().Count == 0) {
                        IssueAtName = string.Empty;
                        ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.wIssueAt)));
                        return false;
                    } else {
                        SelectedIssueAt = PersonTraveIssueAt.Where(dl => dl.Title == IssueAtName).FirstOrDefault();
                    }
                } else if (!string.IsNullOrWhiteSpace(IssueAtName) && (PersonTraveIssueAt == null || PersonTraveIssueAt.Count == 0)) {
                    IssueAtName = string.Empty;
                    ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.wIssueAt)));
                    return false;
                }
            }
            if (!IsClientSettingInfo && PersonTravelResultData.wPersonRID.Equals(0)) {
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
            } else {
                Run_SaveCommand();
                return false;
            }

            //return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            try {

                if (PersonTravelResultData.wIssueAt == null)
                    PersonTravelResultData.wIssueAt = "";
                if (PersonTravelResultData.wRemark == null)
                    PersonTravelResultData.wRemark = "";

                if (IsClientSettingInfo && PersonTravelResultData != null) {

                    if (PersonTraveIssueAt != null && PersonTraveIssueAt.Count > 0 && !string.IsNullOrEmpty(PersonTravelResultData.wIssueAt)) {
                        if (PersonTraveIssueAt.Where(objIssueAt => objIssueAt.Key.ToLower().Equals(PersonTravelResultData.wIssueAt.ToLower())).FirstOrDefault() != null) {
                            PersonTravelResultData.wIssueName = PersonTraveIssueAt.Where(objIssueAt => objIssueAt.Key.ToLower().Equals(PersonTravelResultData.wIssueAt.ToLower())).FirstOrDefault().Title;
                        }
                    }

                    if (PersonTraveldType != null && PersonTraveldType.Count > 0 && !string.IsNullOrEmpty(PersonTravelResultData.wIDType)) {
                        if (PersonTraveldType.Where(objTraveld => objTraveld.Key.ToLower().Equals(PersonTravelResultData.wIDType.ToLower())).FirstOrDefault() != null) {
                            PersonTravelResultData.wDocumentName = PersonTraveldType.Where(objTraveld => objTraveld.Key.ToLower().Equals(PersonTravelResultData.wIDType.ToLower())).FirstOrDefault().Title;
                        }
                    }

                    PersonTravelResultData.wExpiryDate = wExpiryDate;
                    PersonTravelResultData.wEnglishPinyin = string.IsNullOrEmpty(PersonTravelResultData.wEnglishPinyin) ? string.Empty : PersonTravelResultData.wEnglishPinyin;
                    //if (__fileData != null && __fileData.Length > 0) {
                    //    PersonTravelResultData.wFileData = new System.Data.Linq.Binary(__fileData);
                    //    string[] _exts = FilePath.Split('.');
                    //    if (_exts != null)
                    //        PersonTravelResultData.wDocExt = _exts[_exts.Length - 1];
                    //}
                    //else {
                    //    PersonTravelResultData.wAgentCodeIn = string.Empty;
                    //}
                    if (ParamIn.bType != null && ParamIn.bType == "PersonTravelDoc") {
                        //foreach (ImageExtension p in SelectedImageList) {
                        //    p.wType = PersonTravelResultData.wIDNo;
                        //}
                        ParamIn.bPageActionType = SelectedImageList;
                    }
                    ParamIn.bData = PersonTravelResultData;
                    ParamOut = ParamIn;
                    Run_CloseCommand(true);
                } else {
                    List<SetPersonTravelDocResult> list = new List<SetPersonTravelDocResult>();
                    list.Add(
                         new SetPersonTravelDocResult {
                             RowID = PersonTravelResultData.RowID,
                             wPersonRID = PersonTravelResultData.wPersonRID,
                             wIDType = PersonTravelResultData.wIDType,
                             wIDNo = PersonTravelResultData.wIDNo,
                             wIssueAt = PersonTravelResultData.wIssueAt,
                             wEnglishPinyin = string.IsNullOrEmpty(PersonTravelResultData.wEnglishPinyin) ? string.Empty : PersonTravelResultData.wEnglishPinyin,
                             //wExpiryDate = PersonTravelResultData.wExpiryDate,
                             wExpiryDate = wExpiryDate,
                             wRemark = PersonTravelResultData.wRemark,
                             wStatus = PersonTravelResultData.wStatus,
                             wUpdBy = base.UpdateUserRid ?? 0,
                             wUpdDt = DateTime.Now,
                         });

                    SetPersonTravelDocRt rt = new SetPersonTravelDocRt();
                    rt.pLst = list.ToArray();
                    rt.bActionType = ParamIn.bActionType.ToString().ToCharArray()[0];
                    rt.bMainCompNo = LoginInfo.wCompMainNo;
                    rt.bIp = LoginInfo.wCurrentIp;
                    _repository.SetPersonTravelDoc(rt, ParamIn.bActionType);
                    Run_CloseCommand();
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Person Travel", ParamIn.bActionType.ToString(), ex.Message));
            } finally {
                IsBusy = false;
            }
            base.Run_SaveCommand();
        }
        #endregion

        #region CloseCommand
        public override bool Before_CloseCommand() {
            if (!IsDirty) {
                IsDirty = ComparePersonTravelDocDtl();
            }
            //return base.Before_CloseCommand();
            bool result = base.Before_CloseCommand();
            if (!result) {
                Run_Base_Command(CommandLst.SaveCommand);
            }
            return result;
        }
        #endregion

        #endregion

        private bool ComparePersonTravelDocDtl() {
            if (PersonTravelResultData.wAgentCodeIn != _oldPersonTravelDocResult.wAgentCodeIn)
                return true;
            else if (PersonTravelResultData.wCName != _oldPersonTravelDocResult.wCName)
                return true;
            else if (PersonTravelResultData.wDocExt != _oldPersonTravelDocResult.wDocExt)
                return true;
            else if (PersonTravelResultData.wDocumentName != _oldPersonTravelDocResult.wDocumentName)
                return true;
            else if (PersonTravelResultData.wEName != _oldPersonTravelDocResult.wEName)
                return true;
            else if (PersonTravelResultData.wEnglishPinyin != _oldPersonTravelDocResult.wEnglishPinyin)
                return true;
            else if (PersonTravelResultData.wExpiryDate != _oldPersonTravelDocResult.wExpiryDate)
                return true;
            else if (PersonTravelResultData.wFileData != _oldPersonTravelDocResult.wFileData)
                return true;
            else if (PersonTravelResultData.wFileDataStreamID != _oldPersonTravelDocResult.wFileDataStreamID)
                return true;
            else if (PersonTravelResultData.wIDNo != _oldPersonTravelDocResult.wIDNo)
                return true;
            else if (PersonTravelResultData.wIDType != _oldPersonTravelDocResult.wIDType)
                return true;
            else if (PersonTravelResultData.wIssueAt != _oldPersonTravelDocResult.wIssueAt)
                return true;
            else if (PersonTravelResultData.wIssueName != _oldPersonTravelDocResult.wIssueName)
                return true;
            else if (PersonTravelResultData.wPersonRID != _oldPersonTravelDocResult.wPersonRID)
                return true;
            else if (PersonTravelResultData.wRemark != _oldPersonTravelDocResult.wRemark)
                return true;
            else if (PersonTravelResultData.wStatus != _oldPersonTravelDocResult.wStatus)
                return true;

            return false;
        }
        char CurrentLineGrp {
            get { return Convert.ToChar(string.IsNullOrEmpty(LoginInfo.wLineGrp) ? " " : LoginInfo.wLineGrp); }
        }

        private void LoadPersonTravelData() {
            IsBusy = true;
            try {

                // LoadPerson();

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

        //private async void LoadPerson() {
        //    ObservableCollection<Option> personTravePersons = new ObservableCollection<Option>();
        //    //string test = "";
        //    var temp = new GetPersonRt {
        //        pAgentCodeIn = null,
        //        pCName = null,
        //        pRole = null,
        //        pStatus = null,
        //        bPageNum = 1,
        //        bPageSize = int.MaxValue,
        //        bLangCd = LoginInfo.wUsrSysLang,
        //        bIp = LoginInfo.wCurrentIp
        //    };

        //    GetPersonRp personLst = await Task.Run(() => _repository.GetPerson(temp));

        //    if (personLst.msg.Equals("OK") && personLst.wRecordCount > 0) {
        //        foreach (GetPerson_MasterResult result in personLst.wLst)
        //            personTravePersons.Add(new Option { Title = result.wCName, Key = result.RowID.ToString() });
        //    }
        //    Persons = personTravePersons;
        //}

        #region Image Data binding and Functions

        #region Add File
        private Byte[] __fileData;

        private Nullable<int> __baggageWeight = null;
        public Nullable<int> BaggageWeight {
            get { return this.__baggageWeight; }
            set {
                Set(() => BaggageWeight, ref __baggageWeight, value);
            }
        }

        private BitmapImage __image;
        public BitmapImage Image {
            get { return this.__image; }
            set {
                Set(() => Image, ref __image, value);
                //IsImageAvailable = (Image != null);
            }
        }
        private ObservableCollection<ImageExtension> __selectedImageList = new ObservableCollection<ImageExtension>();
        public ObservableCollection<ImageExtension> SelectedImageList {
            get { return this.__selectedImageList; }
            set {
                Set(() => SelectedImageList, ref __selectedImageList, value);
                RaisePropertyChanged("Image");
            }
        }


        private int __imageWidth;
        public int ImageWidth {
            get { return this.__imageWidth; }
            set {
                Set(() => ImageWidth, ref __imageWidth, value);

            }
        }

        private int __imageHeight;
        public int ImageHeight {
            get { return this.__imageHeight; }
            set {
                Set(() => ImageHeight, ref __imageHeight, value);
            }
        }

        private bool __isImageAvailable;
        public bool IsImageAvailable {
            get { return this.__isImageAvailable; }
            set {
                Set(() => IsImageAvailable, ref __isImageAvailable, value);
            }
        }

        private string __filePath;
        public string FilePath {
            get { return this.__filePath; }
            set {
                Set(() => FilePath, ref __filePath, value);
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

        private ICommand __deleteFile;
        public ICommand DeleteFile {
            get {
                if (__deleteFile == null) {
                    __deleteFile = new RelayCommand(() => DeleteFileData());
                }
                return __deleteFile;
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
            ImageExtension _imageDetails = pRecord as ImageExtension;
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

        private string __accountNo;
        public string AccountNo {
            get { return this.__accountNo; }
            set {
                Set(() => AccountNo, ref __accountNo, value);
            }
        }
        private string __issueAtName;
        public string IssueAtName {
            get { return this.__issueAtName; }
            set {
                Set(() => IssueAtName, ref __issueAtName, value);
            }
        }
        private void DeleteFileData() {
            try {
                if (MessageBox.Show(Lang.msgAskConfirmDelFile, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                    __fileData = null;
                    Image = null;
                    ImageHeight = 0;
                    ImageWidth = 0;
                    PersonTravelResultData.wFileData = null;
                    PersonTravelResultData.wDocExt = string.Empty;
                    PersonTravelResultData.wDocumentName = string.Empty;
                    SetDocumentRt rt = new SetDocumentRt();
                    List<GetDocumentResult> GetDocumentResultList = new List<GetDocumentResult>();
                    GetDocumentResultList.Add(new GetDocumentResult {
                        RowID = PersonTravelResultData.wRefRID,
                        wCageCodeIn = LoginInfo.wCageCodeIn,
                        wCompNo = LoginInfo.wCompMainNo,
                        wFileData = __fileData,
                        wDesc = "Image File",
                        wType = string.IsNullOrEmpty(PersonTravelResultData.wIDType) ? "" : PersonTraveldType.Where(objTraveld => objTraveld.Key.ToLower().Equals(PersonTravelResultData.wIDType.ToLower())).FirstOrDefault().Title, //getPersonTravelDocResult.wDocumentName,
                        wDocExt = PersonTravelResultData.wDocExt,
                        wRefTable = "mPersonTravelDoc",
                        wDocName = PersonTravelResultData.wDocumentName,
                        wCategory = "Customer",
                        wStatus = 'T',
                        wUpdBy = base.UpdateUserRid ?? 0,
                        wUpdDt = DateTime.Now,
                    });
                    rt.pDocumentModel = GetDocumentResultList.ToArray();
                    rt.bUsrId = LoginInfo.wUserId;
                    rt.bMainCompNo = LoginInfo.wCompMainNo;
                    rt.bActionType = 'D';
                    rt.bIp = LoginInfo.wCurrentIp;
                    _repository.SetDocument(rt);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "SaveFileData", ParamIn.bActionType.ToString(), ex.Message));
            }
        }

        private void AddFileData() {
            //if (PersonTravelResultData.RowID <= 0) {
            //    ShowMessage(DialogType.Caution, string.Format(Lang.wPersonTravelDocFirstSave, string.Concat(Lang.wPersonTravelDoc, " " + Lang.wPerson)));
            //    return;
            //}
            FilePath = "";
            __fileData = null;
            OpenFileDialog openFileDialog = new OpenFileDialog();
            openFileDialog.Filter = "Image Files(*.jpeg,*.png,*.jpg,*.gif)|*.jpeg;*.png;*.jpg;*.gif|PDF Files (*.pdf)|*.pdf|Doc Files(*.doc,*.docx)|*.doc;*.docx";
            if (openFileDialog.ShowDialog() == true) {
                RenderImageFromPath(openFileDialog.FileName);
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
                RenderImageFromPath(files.FirstOrDefault());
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
                if (new string[] { ".jpeg", ".png", ".jpg", ".gif" }.Contains(extension)) {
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
                //PersonTravelResultData.wRefRID = 0;
                IsDirty = true;
                string[] _exts = FilePath.Split('.');
                if (_exts != null)
                    PersonTravelResultData.wDocExt = _exts[_exts.Length - 1];
                SelectedImageList.Add(new ImageExtension(0, PersonTravelResultData.RowID, Image, _exts[_exts.Length - 1], __fileData, wDocName, PersonTravelResultData.wRefRID));
            }
        }
        #endregion

        #region Load Image
        //public GetDocumentByRowID_MasterResult[] GetDocumentByRowID = null;

        public void LoadImage(long RowID) {
            GetDocumentByRowIDRt _rt = new GetDocumentByRowIDRt() {
                pRowID = RowID,
                pAgentCodeIn = PersonTravelResultData.wAgentCodeIn,
                bIp = LoginInfo.wCurrentIp
            };
            GetDocumentByRowIDRp _u = _repository.GetDocumentByRowID(_rt);
            if (_u.msg == "OK") {
                if (_u.wRecordCount > 0) {
                    try {
                        GetDocumentByRowID_MasterResult[] _lst = _u.wLst;
                        foreach (var pLst in _lst) {
                            __fileData = pLst.wFileData.ToArray();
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
                            SelectedImageList.Add(new ImageExtension(pLst.RowID, RowID, Image, pLst.wDocExt, __fileData, pLst.wDocName));
                        }
                    } catch (Exception ex) {

                        ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "LoadImage ", ParamIn.bActionType.ToString(), ex.Message));
                    }
                }
            }
        }


        #endregion

        #endregion

        private ICommand __deleteVisaImageCmomand;
        public ICommand DeleteVisaImageCmomand {
            get {
                return __deleteVisaImageCmomand ?? (__deleteVisaImageCmomand = new RelayCommand<ImageExtension>((param) => DeleteFileData(param)));
            }
        }

        private void DeleteFileData(ImageExtension param) {
            try {
                if (MessageBox.Show(Lang.msgAskConfirmDelFile, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                    __fileData = null;
                    Image = null;
                    ImageHeight = 0;
                    ImageWidth = 0;
                    PersonTravelResultData.wFileData = null;
                    PersonTravelResultData.wDocExt = string.Empty;
                    PersonTravelResultData.wDocumentName = string.Empty;
                    SetDocumentRt rt = new SetDocumentRt();
                    List<GetDocumentResult> GetDocumentResultList = new List<GetDocumentResult>();
                    GetDocumentResultList.Add(new GetDocumentResult {
                        RowID = param.RowID, //PersonTravelResultData.wRefRID,
                        wCageCodeIn = LoginInfo.wCageCodeIn,
                        wCompNo = LoginInfo.wCompMainNo,
                        wFileData = __fileData,
                        wDesc = "Image File",
                        wType = string.IsNullOrEmpty(PersonTravelResultData.wIDType) ? "" : PersonTraveldType.Where(objTraveld => objTraveld.Key.ToLower().Equals(PersonTravelResultData.wIDType.ToLower())).FirstOrDefault().Title, //getPersonTravelDocResult.wDocumentName,
                        wDocExt = PersonTravelResultData.wDocExt,
                        wRefTable = "mPersonTravelDoc",
                        wDocName = PersonTravelResultData.wDocumentName,
                        wCategory = "Customer",
                        wStatus = 'T',
                        wUpdBy = base.UpdateUserRid ?? 0,
                        wUpdDt = DateTime.Now,
                    });
                    rt.pDocumentModel = GetDocumentResultList.ToArray();
                    rt.bUsrId = LoginInfo.wUserId;
                    rt.bMainCompNo = LoginInfo.wCompMainNo;
                    rt.bActionType = 'D';
                    rt.bIp = LoginInfo.wCurrentIp;
                    var rp = _repository.SetDocument(rt);
                    if (rp.msg.Equals("OK"))
                        SelectedImageList.Remove(param);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "SaveFileData", ParamIn.bActionType.ToString(), ex.Message));
            }
        }


        //鼠标点击打开证件
        public void TravelDocImage_MouseLeftButtonDown(object sender, MouseButtonEventArgs e) {
            //图片
            if (new string[] { ".jpeg", ".png", ".jpg", ".gif" }.Contains(this.FilePath != null ? Path.GetExtension(this.FilePath) : null) || new string[] { "jpeg", "png", "jpg", "gif" }.Contains(PersonTravelResultData.wDocExt)) {
                Image image = sender as Image;
                if (image != null)
                    this.ShowTravelDocImage(image.Source, Window.GetWindow(image));
            } else {

            }
        }

        private void ShowTravelDocImage(ImageSource source, Window owner) {
            if (source != null) {
                var image = new Image {
                    ForceCursor = true,
                    Source = source,
                    Stretch = Stretch.None,
                    HorizontalAlignment = HorizontalAlignment.Center,
                    VerticalAlignment = VerticalAlignment.Center
                };

                Behavior behavior = new MouseDragElementBehavior();
                behavior.Attach(image);
                Interaction.GetBehaviors(image).Add(behavior);

                new Window {
                    Content = image,
                    Owner = owner,
                    WindowStartupLocation = WindowStartupLocation.CenterScreen,
                    WindowState = WindowState.Maximized
                }.ShowDialog();
            }
        }
    }

}
