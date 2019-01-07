using GalaSoft.MvvmLight.Command;
using GalaSoft.MvvmLight.Messaging;
using RollsMary.Base.Model;
using RollsMary.Base.SystemClass;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Place.Model;
using RollsMary.Place.PlaceService;
using RollsMary.Place.Service;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Model;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Diagnostics;
using System.Linq;
using System.Threading;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Media;
using System.Windows.Media.Imaging;
using System.Windows.Threading;

namespace RollsMary.Place.ViewModel {

    public class PlaceFloorPlanViewModel : Base.ViewModel.ViewModelBase, IDragableContainer {

        public override void Cleanup() {
            __ucCompanyVM.Cleanup();
            Messenger.Default.Unregister<UpdateRowIDMessage>(this, OnUpdateRowIDMessage);
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PlaceFloorPlanViewModel>(TypeKey);
        }

        public static void LaunchOnScreenKeyboard() {
            //var processes = Process.GetProcessesByName("osk").ToArray();
            //if (processes.Any())
            //    return;
            //var keyboardManagerPath = Directory.GetCurrentDirectory() + "\\KeyboardExecuter.exe";//System.Reflection.Assembly.GetExecutingAssembly().Location + "\\KeyboardExecuter.exe";
            //Process.Start(keyboardManagerPath);

        }

        public static void KillOnScreenKeyboard() {
            var processes = Process.GetProcessesByName("osk").ToArray();
            foreach (var proc in processes) {
                proc.Kill();
            }
        }

        #region private properties

        private IPlaceRepository __repository;
        private int FLOOR_PLAN_HEIGHT = 711;

        #endregion private properties

        public PlaceFloorPlanViewModel(IPlaceRepository pRepository) {
            __repository = pRepository;
            Application.Current.Dispatcher.BeginInvoke(DispatcherPriority.Normal, (ThreadStart)delegate () {
                LaunchOnScreenKeyboard();
            });

        }

        #region commands

        private RelayCommand<object> __rotateCommand;
        public RelayCommand<object> RotateCommand {
            get {
                if (__rotateCommand == null) {
                    __rotateCommand = new RelayCommand<object>(OnRotateCommand);
                }
                return __rotateCommand;
            }
        }

        private RelayCommand<object> __touchMouseEnterCommand;
        public RelayCommand<object> TouchMouseEnterCommand {
            get {
                if (__touchMouseEnterCommand == null) {
                    __touchMouseEnterCommand = new RelayCommand<object>(OnTouchMouseEnterCommand);
                }
                return __touchMouseEnterCommand;
            }
        }

        private RelayCommand<object> __designerCanvasLoadedCommand;
        public RelayCommand<object> DesignerCanvasLoadedCommand {
            get {
                if (__designerCanvasLoadedCommand == null) {
                    __designerCanvasLoadedCommand = new RelayCommand<object>(OnDesignerCanvasLoadedCommand);
                }
                return __designerCanvasLoadedCommand;
            }
        }

        private RelayCommand<object> __backgroundTouchCommandCommand;

        public RelayCommand<object> BackgroundTouchCommand {
            get {
                if (__backgroundTouchCommandCommand == null) {
                    __backgroundTouchCommandCommand = new RelayCommand<object>(OnBackgroundTouchCommand);
                }
                return __backgroundTouchCommandCommand;
            }
        }



        private RelayCommand<object> __customerTouchUpCommand;

        public RelayCommand<object> CustomerTouchUpCommand {
            get {
                if (__customerTouchUpCommand == null) {
                    __customerTouchUpCommand = new RelayCommand<object>(OnCustomerTouchUpCommand);
                }
                return __customerTouchUpCommand;
            }
        }

        private RelayCommand<object> __customerMouseEnterCommand;

        public RelayCommand<object> CustomerMouseEnterCommand {
            get {
                if (__customerMouseEnterCommand == null) {
                    __customerMouseEnterCommand = new RelayCommand<object>(OnCustomerMouseEnterCommand);
                }
                return __customerMouseEnterCommand;
            }
        }

        private RelayCommand<object> __customerMouseLeaveCommand;

        public RelayCommand<object> CustomerMouseLeaveCommand {
            get {
                if (__customerMouseLeaveCommand == null) {
                    __customerMouseLeaveCommand = new RelayCommand<object>(OnCustomerMouseLeaveCommand);
                }
                return __customerMouseLeaveCommand;
            }
        }

        private RelayCommand<object> __popupMouseEnterCommand;

        public RelayCommand<object> PopupMouseEnterCommand {
            get {
                if (__popupMouseEnterCommand == null) {
                    __popupMouseEnterCommand = new RelayCommand<object>(OnPopupMouseEnterCommand);
                }
                return __popupMouseEnterCommand;
            }
        }

        private RelayCommand<object> __popupMouseLeaveCommand;

        public RelayCommand<object> PopupMouseLeaveCommand {
            get {
                if (__popupMouseLeaveCommand == null) {
                    __popupMouseLeaveCommand = new RelayCommand<object>(OnPopupMouseLeaveCommand);
                }
                return __popupMouseLeaveCommand;
            }
        }

        private RelayCommand<object> __editCustomerCommand;

        public RelayCommand<object> EditCustomerCommand {
            get {
                if (__editCustomerCommand == null) {
                    __editCustomerCommand = new RelayCommand<object>(OnEditCustomerCommand);
                }
                return __editCustomerCommand;
            }
        }

        private RelayCommand<object> __closeCustomerPopupCommand;

        public RelayCommand<object> CloseCustomerPopupCommand {
            get {
                if (__closeCustomerPopupCommand == null) {
                    __closeCustomerPopupCommand = new RelayCommand<object>(OnCloseCustomerPopupCommand);
                }
                return __closeCustomerPopupCommand;
            }
        }

        private RelayCommand __newCustWinLossCommand;

        public RelayCommand NewCustWinLossCommand {
            get {
                if (__newCustWinLossCommand == null)
                    __newCustWinLossCommand = new RelayCommand(OnNewCustWinLossCommand);
                return __newCustWinLossCommand;
            }
        }

        private RelayCommand<object> __closeTableDetailsCommand;

        public RelayCommand<object> CloseTableDetailsCommand {
            get {
                if (__closeTableDetailsCommand == null)
                    __closeTableDetailsCommand = new RelayCommand<object>(OnCloseTableDetailsCommand);

                return __closeTableDetailsCommand;
            }
        }

        #endregion commands

        #region getters and setters
        private UcCompanyViewModel __ucCompanyVM;

        public UcCompanyViewModel UcCompanyVM {
            get {
                if (__ucCompanyVM == null) {
                    __ucCompanyVM = new UcCompanyViewModel();
                    __ucCompanyVM.IsShowCurrCode = false;
                    __ucCompanyVM.IsShowLocation = true;
                    __ucCompanyVM.IsShowAllCurrency = true;
                    __ucCompanyVM.PropertyChanged += __ucCompanyVM_PropertyChanged;
                }
                return __ucCompanyVM;
            }
        }

        private UcColorIndicatorViewModel __ucColorIndicatorVM;

        public UcColorIndicatorViewModel UcColorIndicatorVM {
            get {
                if (__ucColorIndicatorVM == null) {
                    __ucColorIndicatorVM = new UcColorIndicatorViewModel();
                    List<Option> _optList = new List<Option>();
                    _optList.Add(new Option() { Title = Lang.global_txtTable + Lang.global_txtType, Color = new SolidColorBrush(Colors.Transparent) });
                    _optList.AddRange(Share.Global.OptionLst.FloorPlanTableTypeLst.Options.ToList());

                    _optList.Add(new Option() { Title = "", Color = new SolidColorBrush(Colors.Transparent) });
                    _optList.Add(new Option() { Title = Lang.global_txtCustomer + Lang.global_txtType, Color = new SolidColorBrush(Colors.Transparent) });
                    _optList.AddRange(Share.Global.OptionLst.FloorPlanCustTypeLst.AllOptions.ToList());

                    _optList.Add(new Option() { Title = "", Color = new SolidColorBrush(Colors.Transparent) });
                    _optList.Add(new Option() { Title = Lang.global_txtCustomer + Lang.global_txtCapital + Lang.global_txtType, Color = new SolidColorBrush(Colors.Transparent) });
                    _optList.AddRange(Share.Global.OptionLst.CustomerAmtTypeLst.Options.ToList());

                    __ucColorIndicatorVM.ColorDataList = _optList;
                }
                return __ucColorIndicatorVM;
            }
            set { Set(() => UcColorIndicatorVM, ref __ucColorIndicatorVM, value); }
        }

        private UcPhotoViewModel __ucPhotoVM;

        public UcPhotoViewModel UcPhotoVM {
            get {
                if (__ucPhotoVM == null) {
                    __ucPhotoVM = new UcPhotoViewModel(Lang.txtUploadPhoto, FileCategory.FLOOR_PLAN.ToString(), "mFloorPlan", UcCompanyVM.SelectedCompany == null ? 0 : UcCompanyVM.SelectedCompany.RowID, FileType.PHOTO.ToString(), true);
                    __ucPhotoVM.borderThickness = 0;
                    __ucPhotoVM.isVisReadOnly = System.Windows.Visibility.Visible;
                    __ucPhotoVM.IsAutoSave = true;
                    __ucPhotoVM.ShowPreview = false;
                    __ucPhotoVM.PropertyChanged += __ucPhotoVM_PropertyChanged;
                }
                return __ucPhotoVM;
            }
        }

        private void __ucPhotoVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (e.PropertyName == "wPhoto") {
                FloorPlanImage = __ucPhotoVM.wPhoto;
            }
        }

        private DesignerCanvas __floorPlanDesignerCanvas;

        public DesignerCanvas FloorPlanDesignerCanvas {
            get { return __floorPlanDesignerCanvas; }
            set { Set(() => FloorPlanDesignerCanvas, ref __floorPlanDesignerCanvas, value); }
        }

        private DataList<FloorPlanDragDropModel> __floorPlanDataList = new DataList<FloorPlanDragDropModel>();

        public DataList<FloorPlanDragDropModel> FloorPlanDataList {
            get { return __floorPlanDataList; }
            set {
                Set(() => FloorPlanDataList, ref __floorPlanDataList, value);
            }
        }

        private ObservableCollection<TableStatusModel> __tableStatusDataList = new ObservableCollection<TableStatusModel>();

        public ObservableCollection<TableStatusModel> TableStatusDataList {
            get { return __tableStatusDataList; }
            set {
                Set(() => TableStatusDataList, ref __tableStatusDataList, value);
            }
        }


        private double __floorPlanOpacity = 1;
        public double FloorPlanOpacity {
            get { return __floorPlanOpacity; }
            set { Set(() => FloorPlanOpacity, ref __floorPlanOpacity, value); }
        }

        private decimal __totalWinLossVal = 0;

        public decimal TotalWinLossVal {
            get { return __totalWinLossVal; }
            set { Set(() => TotalWinLossVal, ref __totalWinLossVal, value); }
        }

        private decimal __totalWinVal = 0;

        public decimal TotalWinVal {
            get { return __totalWinVal; }
            set { Set(() => TotalWinVal, ref __totalWinVal, value); }
        }

        private decimal __totalLossVal = 0;

        public decimal TotalLossVal {
            get { return __totalLossVal; }
            set { Set(() => TotalLossVal, ref __totalLossVal, value); }
        }

        private int __toTalNumberOfCustomer = 0;

        public int ToTalNumberOfCustomer {
            get { return __toTalNumberOfCustomer; }
            set { Set(() => ToTalNumberOfCustomer, ref __toTalNumberOfCustomer, value); }
        }

        private BitmapImage __floorPlanImage = null;

        public BitmapImage FloorPlanImage {
            get { return __floorPlanImage; }
            set {
                Set(() => FloorPlanImage, ref __floorPlanImage, value);
                if (__floorPlanImage != null) {
                    double _realFloorPlanWidth = __floorPlanImage.Width;
                    double _realFloorPlanHeight = __floorPlanImage.Height;

                    double _percent = (double)FLOOR_PLAN_HEIGHT / _realFloorPlanHeight * 100;

                    if (_percent < 100)
                        _percent = 100;

                    if (_realFloorPlanHeight > FLOOR_PLAN_HEIGHT)
                        ZoomBoxPercent = _percent;
                    else
                        ZoomBoxPercent = 100;

                    FloorPlanContainerWidth = _realFloorPlanWidth * ZoomBoxPercent / 100;
                    FloorPlanContainerHeight = _realFloorPlanHeight * ZoomBoxPercent / 100;

                    if (SysInfo.IsTouchDevice)
                        FloorPlanContainerWidth = 1150;

                    FloorPlanWidth = _realFloorPlanWidth;
                    FloorPlanHeight = _realFloorPlanHeight;
                }
            }
        }

        private double __zoomBoxRatio = 100;

        public double ZoomBoxPercent {
            get { return __zoomBoxRatio; }
            set { Set(() => ZoomBoxPercent, ref __zoomBoxRatio, value); }
        }

        private double __floorPlanWidth = double.NaN;

        public double FloorPlanWidth {
            get { return __floorPlanImage == null ? double.NaN : __floorPlanWidth; }
            set { Set(() => FloorPlanWidth, ref __floorPlanWidth, value); }
        }

        private double __floorPlanHeight = double.NaN;

        public double FloorPlanHeight {
            get { return __floorPlanImage == null ? double.NaN : __floorPlanHeight; }
            set { Set(() => FloorPlanHeight, ref __floorPlanHeight, value); }
        }

        private double __floorPlanContainerWidth = double.NaN;

        public double FloorPlanContainerWidth {
            get { return __floorPlanImage == null ? double.NaN : __floorPlanContainerWidth; }
            set { Set(() => FloorPlanContainerWidth, ref __floorPlanContainerWidth, value); }
        }

        private double __floorPlanContainerHeight = double.NaN;

        public double FloorPlanContainerHeight {
            get { return __floorPlanImage == null ? double.NaN : __floorPlanContainerHeight; }
            set { Set(() => FloorPlanContainerHeight, ref __floorPlanContainerHeight, value); }
        }

        private int __popupLeft = 0;

        public int PopupLeft {
            get { return __popupLeft; }
            set { Set(() => PopupLeft, ref __popupLeft, value); }
        }

        private int __popupTop = 0;

        public int PopupTop {
            get { return __popupTop; }
            set { Set(() => PopupTop, ref __popupTop, value); }
        }

        private CustItemModel __popupData = new CustItemModel();

        public CustItemModel PopupData {
            get { return __popupData; }
            set { Set(() => PopupData, ref __popupData, value); }
        }

        private double wMultiplyValue {
            get {
                double _rtn = 0;
                if (double.TryParse(SysInfo.mSysTable.Where(w => w.wItemCode == "FLOOR_PLAN_MULTIPLE_VALUE").Select(s => s.wValue).FirstOrDefault() ?? "", out _rtn))
                    return _rtn;
                else
                    return 1;
            }
        }

        //mSysTable  Record
        private GetSysTable_ByItemCode_PlaceResult __lineStrokeThicknessLevelResult = null;
        private GetSysTable_ByItemCode_PlaceResult __lineStrokeColorResult = null;

        private DoubleCollection _LineStrokeDashes = new DoubleCollection { 0.35, 2.3 };// 0.7, 2.3
        public DoubleCollection LineStrokeDashs {
            get { return _LineStrokeDashes; }
            set {
                Set(() => LineStrokeDashs, ref _LineStrokeDashes, value);
            }
        }

        private int __lineStrokeThicknessLevel = 5;
        public int LineStrokeThicknessLevel {
            get { return __lineStrokeThicknessLevel; }
            set {
                Set(() => LineStrokeThicknessLevel, ref __lineStrokeThicknessLevel, value);
                LineStrokeThickness = LineStrokeThicknessLevel / 3.3;
                //Save到mSysTable
                if (__lineStrokeColorResult != null && __lineStrokeThicknessLevelResult.wValue != __lineStrokeThicknessLevel.ToString()) {
                    __lineStrokeThicknessLevelResult.wValue = __lineStrokeThicknessLevel.ToString();
                    SaveLineSet(__lineStrokeThicknessLevelResult);
                }
            }
        }


        private double _lineStrokeThickness = 1.5;
        public double LineStrokeThickness {
            get { return _lineStrokeThickness; }
            set { Set(() => LineStrokeThickness, ref _lineStrokeThickness, value); }
        }


        private Color __lineStrokeColorSelectObj = Color.FromArgb(1, 255, 0, 0);
        public Color LineStrokeColorSelectObj {
            get { return __lineStrokeColorSelectObj; }
            set {
                Set(() => LineStrokeColorSelectObj, ref __lineStrokeColorSelectObj, value);
                LineStrokeColor = new System.Windows.Media.SolidColorBrush(__lineStrokeColorSelectObj);
                //Save到mSysTable
                if (__lineStrokeColorResult != null && __lineStrokeColorResult.wValue != __lineStrokeColorSelectObj.ToString()) {
                    __lineStrokeColorResult.wValue = __lineStrokeColorSelectObj.ToString();
                    SaveLineSet(__lineStrokeColorResult);
                }

            }
        }


        private Brush __lineStrokeColor = new SolidColorBrush(Color.FromArgb(1, 255, 0, 0));
        public Brush LineStrokeColor {
            get { return __lineStrokeColor; }
            set {
                Set(() => LineStrokeColor, ref __lineStrokeColor, value);
            }
        }


        private List<string> __ignoreList;
        private List<string> IgnoreList {
            get {
                if (__ignoreList == null) {
                    __ignoreList = new List<string>();
                    __ignoreList.Add("wImage");//因為wImage這個屬性是一直new的，又不需要保存到數據庫，所以忽略
                }
                return __ignoreList;
            }
        }

        #endregion getters and setters

        #region public functions

        public override void Preload() {

            Run_Base_Command(CommandLst.SearchCommand);
            RegisterMessage();
            base.Preload();
        }

        public override void Set_ViewModel() {
            this.FunctionCd = ViewModelCode.PLACE_FLOOR_PLAN;
            TitleName = Lang.typePLACE_FLOOR_PLAN_Core;
            base.Set_ViewModel();
        }

        public override bool Before_SearchCommand() {
            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            LoadData();
            base.Run_SearchCommand();
        }

        public override bool Before_SaveCommand() {
            //if (FloorPlanDataList.GetChange().Count == 0) {
            //    ShowMessage(DialogType.Caution, Lang.global_msgNoChange);
            //    return false;
            //}
            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            SaveData();

            base.Run_SaveCommand();
        }


        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            if (pParam != null) {
                PlaceActionType _pat = (PlaceActionType)pParam.bPageActionType;

                if (_pat.HasFlag(PlaceActionType.ENTER)) {
                    if (pParam.bData is GetRollTranInForPlaceByCageResult)
                        pParam.bData = NewCustWinLoss(pParam.bData as GetRollTranInForPlaceByCageResult);

                    // CreatePopup(typeof(PlaceCustDtlView), "", pParam, true, pParam.bActionType,true);
                    Messenger.Default.Send(new FunctionMessage {
                        pLibraryName = "RollsMary.Place.dll",
                        pNamespace = "RollsMary.Place.View.PlaceCustDtlView",
                        pRtnToken = "",
                        pAuthorized = null,
                        pParentTypeKey = TypeKey,
                        pCallMethod = CallMethod.Popup,
                        IsPopupButton = true,
                        pActionType = pParam.bActionType,
                        IsPopupAutoLocation = false,
                        //IsFixedHeight = true, //Fix  Popup 可以跟番果 main page location (dual mon)
                        IsPopupFullScreen = true,
                        pScrollBarVisibility = ScrollBarVisibility.Disabled,
                        pParam = pParam
                    });
                }
                if (_pat.HasFlag(PlaceActionType.EDIT)) {
                    if (pParam.bData is GetCustWinLoss_PLACEResult) {
                        //CreatePopup(typeof(PlaceCustDtlView), "", pParam, true, pParam.bActionType, true);
                        Messenger.Default.Send(new FunctionMessage {
                            pLibraryName = "RollsMary.Place.dll",
                            pNamespace = "RollsMary.Place.View.PlaceCustDtlView",
                            pRtnToken = "",
                            pAuthorized = null,
                            pParentTypeKey = TypeKey,
                            pCallMethod = CallMethod.Popup,
                            IsPopupButton = true,
                            pActionType = pParam.bActionType,
                            IsPopupAutoLocation = false,
                            //IsFixedHeight = true, //Fix  Popup 可以跟番果 main page location (dual mon)
                            IsPopupFullScreen = true,
                            pScrollBarVisibility = ScrollBarVisibility.Disabled,
                            pParam = pParam
                        });
                    }
                }
                if (_pat.HasFlag(PlaceActionType.SEAT_CHANGE)) {
                    if (pParam.bData is List<FloorPlanSeatModel>) {
                        __repository.SetFloorPlanSeat(pParam.bData as List<FloorPlanSeatModel>);
                    }
                }
            }
        }

        //public override void Run_ListViewExportCommand(object pListView) {
        //    base.Base_ListViewExport<TableStatusModel>(pListView);
        //}

        #endregion public functions

        #region private functions

        private async void LoadData(bool isRefresh = false) {
            List<FloorPlanDragDropModel> _lst = new List<FloorPlanDragDropModel>();
            List<TableStatusModel> _tableList = new List<TableStatusModel>();

            IsBusy = true;
            try {
                GetFloorPlanRp _rp = await __repository.GetFloorPlan(UcCompanyVM.wCompNo, UcCompanyVM.wCageCodeIn, "", "", true, 99999, 1);
                if (_rp != null && _rp.wLst != null) {
                    double _multipleVal = 1;
                    if (!double.TryParse(Share.Global.SysInfo.mSysTable.Where(w => w.wItemCode == "FLOOR_PLAN_MULTIPLE_VALUE").Select(s => s.wValue).FirstOrDefault() ?? "", out _multipleVal))
                        _multipleVal = 1;

                    _lst = _rp.wLst
                            .GroupBy(gb => gb.wTableCodeIn)
                            .Select(q => new FloorPlanDragDropModel() {
                                RowID = q.Where(t => t.wType == "PLACE_TABLE").Select(s => s.RowID).FirstOrDefault(),
                                wBookingCount = q.Sum(s => s.wBookingCount),
                                wCompCName = q.Select(s => s.wCompCName).FirstOrDefault(),
                                wCompEName = q.Select(s => s.wCompEName).FirstOrDefault(),
                                wCompNo = q.Select(s => s.wCompNo).FirstOrDefault(),
                                wCageCodeIn = q.Select(s => s.wCageCodeIn).FirstOrDefault(),
                                wCompSeq = q.Select(s => s.wCompSeq).FirstOrDefault(),
                                wCustCapital = q.Sum(s => s.wCustCapital ?? 0),
                                wCustRolling = q.Sum(s => s.wCustRolling ?? 0),
                                wCustWinLoss = q.Sum(s => s.wCustWinLoss ?? 0),
                                wCustList = new DataList<CustItemModel>(q.Where(w => w.wType == "PLACE_SEAT")
                                            .Select(s =>
                                                new CustItemModel() {
                                                    RowID = ((s.wSeatID ?? 0) == 0) ? -1 : s.wWinLossRowID ?? 0, //use the unqiue key CustWinLossTran RID
                                                    wCustWinLossTranRID = ((s.wSeatID ?? 0) == 0) ? -1 : s.wWinLossRowID ?? 0,
                                                    wCustName = s.wCustName,
                                                    wTableCodeIn = s.wTableCodeIn,
                                                    wDisplayID = (s.wSeatID ?? 0) == 0 ? Convert.ToInt32(s.wObjectId ?? 0) : (s.wSeatID ?? 0),
                                                    wSeatID = s.wSeatID,
                                                    wShowType = ((s.wSeatID ?? 0) == 0) ? "" : s.wShowType,
                                                    wOperateType = ((s.wSeatID ?? 0) == 0) ? "" : s.wOperateType,
                                                    wCustCapital = ((s.wSeatID ?? 0) == 0) ? 0 : s.wCustCapital ?? 0,
                                                    wCustRolling = ((s.wSeatID ?? 0) == 0) ? 0 : s.wCustRolling ?? 0,
                                                    wCustWinLoss = ((s.wSeatID ?? 0) == 0) ? 0 : s.wCustWinLoss ?? 0,
                                                    wCurrCode = ((s.wSeatID ?? 0) == 0) ? "" : s.wCurrCode,
                                                    wAgentCode = ((s.wSeatID ?? 0) == 0) ? "" : s.wAgentCode,
                                                    wAgentCodeIn = ((s.wSeatID ?? 0) == 0) ? "" : s.wAgentCodeIn,
                                                    wAgentName = ((s.wSeatID ?? 0) == 0) ? "" : s.wCName,
                                                    wAccountType = ((s.wSeatID ?? 0) == 0) ? "" : s.wAccountType,
                                                    wLevelType = ((s.wSeatID ?? 0) == 0) ? "" : SysInfo.mLookup.Where(w => w.wType == "AGENTLEVEL" && w.wCode == s.wLevelType).Select(g => g.wTitle).FirstOrDefault() ?? "",
                                                    wAgentType = ((s.wSeatID ?? 0) == 0) ? "" : SysInfo.mLookup.Where(w => w.wType == "AGENTTYPE" && w.wCode == s.wAgentType).Select(g => g.wTitle).FirstOrDefault() ?? "",
                                                    wTextLeft = s.wSeatLeft,
                                                    wTextTop = s.wSeatTop,
                                                    wOrgSeatLeft = s.wSeatLeft,
                                                    wOrgSeatTop = s.wSeatTop,
                                                    wStoreLock = ((s.wSeatID ?? 0) == 0) ? '\0' : s.wStoreLock ?? '\0',
                                                    wGrpTotAmt_Cash = ((s.wSeatID ?? 0) == 0) ? 0 : s.wStoreCashChip ?? 0,
                                                    wMthInterestAmt = ((s.wSeatID ?? 0) == 0) ? 0 : s.wMthInterestAmt ?? 0,
                                                    wCapitalAmt = ((s.wSeatID ?? 0) == 0) ? 0 : s.wCapitalAmt ?? 0,
                                                    wCreateDate = ((s.wSeatID ?? 0) == 0) ? DateTime.MinValue : s.wCreateDate ?? DateTime.MinValue,
                                                    wCapitalRemark = ((s.wSeatID ?? 0) == 0) ? "" : s.wCapitalRemark,
                                                    wRollTypeCode = ((s.wSeatID ?? 0) == 0) ? null : s.wRollTypeCode,
                                                    wIsGambleTableUp = ((s.wSeatID ?? 0) == 0) ? null : s.wIsGambleTableUp,
                                                    wIsShareGame = ((s.wSeatID ?? 0) == 0) ? null : s.wIsShareGame,
                                                    wCustRemark = ((s.wSeatID ?? 0) == 0) ? "" : s.wCustRemark,
                                                    wLikeRemark = ((s.wSeatID ?? 0) == 0) ? "" : s.wLikeRemark,
                                                    wWLRemark = ((s.wSeatID ?? 0) == 0) ? "" : s.wWLRemark,
                                                    wFollowStaff = ((s.wSeatID ?? 0) == 0) ? "" : s.wFollowStaff,
                                                    wCardCode = ((s.wSeatID ?? 0) == 0) ? "" : s.wCardCode,
                                                    wStartDateTimStr = ((s.wSeatID ?? 0) == 0) ? "" : s.wStartTime == null ? "" : ((DateTime)s.wStartTime).ToString(ConstantString.STR_DATETIME),
                                                    wCustType = ((s.wSeatID ?? 0) == 0) ? "EMPTY" : "",
                                                    wCustAmtType = ((s.wSeatID ?? 0) == 0) ? "EMPTY" : "",
                                                    wHeight = q.Select(r => r.wHeight).FirstOrDefault(),
                                                    wWidth = q.Select(r => r.wWidth).FirstOrDefault()
                                                }).ToList()),
                                wCustCount = q.Sum(s => s.wCustCount),
                                wHeight = q.Where(t => t.wType == "PLACE_TABLE").Select(s => s.wHeight).FirstOrDefault(),
                                wLeft = q.Where(t => t.wType == "PLACE_TABLE").Select(s => s.wLeft).FirstOrDefault(),
                                wOperateType = q.Select(s => s.wOperateType).FirstOrDefault(),
                                wRemark = q.Select(s => s.wRemark).FirstOrDefault(),
                                wRoomCName = q.Select(s => s.wRoomCName).FirstOrDefault(),
                                wRoomEName = q.Select(s => s.wRoomEName).FirstOrDefault(),
                                wRotation = q.Where(t => t.wType == "PLACE_TABLE").Select(s => s.wRotation).FirstOrDefault(),
                                wShowType = q.Select(s => s.wShowType).FirstOrDefault(),
                                wStatus = q.Select(s => s.wStatus).FirstOrDefault(),
                                wTableCName = q.Select(s => s.wTableCName).FirstOrDefault(),
                                wTableCodeIn = q.Select(s => s.wTableCodeIn).FirstOrDefault(),
                                wTableEName = q.Select(s => s.wTableEName).FirstOrDefault(),
                                wUsageStatus = q.Select(s => s.wUsagedStatus).FirstOrDefault(),
                                wTop = q.Where(t => t.wType == "PLACE_TABLE").Select(s => s.wTop).FirstOrDefault(),
                                wType = q.Where(t => t.wType == "PLACE_TABLE").Select(s => s.wType).FirstOrDefault(),
                                wWidth = q.Where(t => t.wType == "PLACE_TABLE").Select(s => s.wWidth).FirstOrDefault(),
                                wMultiplyValue = _multipleVal,
                                wSeatBitMask = q.Select(s => new { s.wCompNo, s.wTableCodeIn, s.wSeatID }).Distinct().Sum(s => (s.wSeatID ?? 0) > 0 ? 1 << ((s.wSeatID ?? 0) - 1) : 0)
                            }).ToList();

                    foreach (FloorPlanDragDropModel _fm in _lst) {
                        List<int> _seatList = _fm.wCustList.Where(w => w.wSeatID != null).Select(s => s.wSeatID ?? 0).Distinct().ToList();
                        foreach (CustItemModel _c in _fm.wCustList) {
                            if ((_c.wSeatID ?? 0) == 0 && _c.wDisplayID == 0) {
                                int _seatID = 1;
                                //20171212 Task #41018 場面V1,V2,PitPad和之後的新版pitpad也需移走4號位
                                while (_seatID <= 9) {
                                    if (!_seatList.Contains(_seatID)) {
                                        _c.wSeatID = _seatID;
                                        _seatList.Add(_seatID);
                                        break;
                                    }

                                    _seatID++; 
                                    if (_seatID == 4) {//Fix 平面圖的Bug: 只係Load到星際, 其他場都load唔到  佢地表示底圖都set唔到 2018-02-11 11:24
                                        _seatID++;
                                    }
                                }
                            }
                            //這裡加上判斷wDisplayID為0的原因是因為要獲取座位的坐標，所以在load完的時候就給wDisplayID賦值過了
                            if (_c.wDisplayID == 0) {
                                _c.wDisplayID = _c.wSeatID ?? 0;
                            }
                        }

                        if (_fm.wCustList.Count() < 8) {
                            int _diff = 8 - _fm.wCustList.Count();
                            for (int i = 0; i < _diff; i++)
                                _fm.wCustList.Add(new CustItemModel() {
                                    RowID = -1,
                                    wCustWinLossTranRID = -1,
                                    wTableCodeIn = _fm.wTableCodeIn,
                                    wWidth = _fm.wWidth,
                                    wHeight = _fm.wHeight,
                                    wCustType = "EMPTY",
                                    wCustAmtType = "EMPTY"
                                });
                        }

                        foreach (CustItemModel _c in _fm.wCustList) {
                            if ((_c.wDisplayID) == 0) {
                                int _tableSeatID = 1;
                                //20171212 Task #41018 場面V1,V2,PitPad和之後的新版pitpad也需移走4號位
                                while (_tableSeatID <= 9) {
                                    if (!_seatList.Contains(_tableSeatID)) {
                                        _c.wDisplayID = _tableSeatID;
                                        _seatList.Add(_tableSeatID);
                                        break;
                                    }

                                    _tableSeatID++;
                                    if (_tableSeatID == 4) {//Fix 平面圖的Bug: 只係Load到星際, 其他場都load唔到  佢地表示底圖都set唔到 2018-02-11 11:24
                                        _tableSeatID++;
                                    }
                                }
                            }
                        }

                        _fm.wCustList = new DataList<CustItemModel>(_fm.wCustList.OrderBy(o => o.wDisplayID).ToList());
                        _fm.wCustList.CollectionChanged -= WCustList_CollectionChanged;
                        _fm.wCustList.CollectionChanged += WCustList_CollectionChanged;
                    }
                }

                GetTableStatusRp _tableRp = await __repository.GetTableStatus();
                if (_tableRp != null && _tableRp != null) {
                    _tableList = _tableRp.wLst.GroupBy(gb => new { gb.wCageCName }).Select(q =>
                        new TableStatusModel() {
                            CageName = q.Key.wCageCName,
                            NumberOfTableAvailableStr = q.Sum(s => s.wNumberOfTableAvailable).ToString() + "/" + q.Sum(s => s.wNumberOfTable).ToString(),
                            NumberOfRoomAvailableStr = q.Count(c => c.wNumberOfTableAvailable > 0).ToString() + "/" + q.Sum(s => s.wNumberOfRoom).ToString(),
                            NumberOfRouteMachineStr = "0",
                            NumberOfCustomerStr = q.Sum(s => s.wCustCount).ToString()
                        }).ToList();
                }

                FloorPlanDataList = new DataList<FloorPlanDragDropModel>(_lst);
                TableStatusDataList = new ObservableCollection<TableStatusModel>(_tableList);
                RefreshTotalValue();

                if (!isRefresh) {
                    if (UcCompanyVM.SelectedCompany != null)
                        UcPhotoVM.wRefRID = UcCompanyVM.SelectedCompany.wCompNo; //Temp use for workaround for WCF bug for UAT

                    FloorPlanImage = UcPhotoVM.wPhoto;
                    //取得Line設置
                    GetLineStroke();
                }


            } catch (Exception ex) {

            } finally {
                IsBusy = false;
            }
        }

        private List<CustItemModel> __custUpdateList = new List<CustItemModel>();

        private void WCustList_CollectionChanged(object sender, System.Collections.Specialized.NotifyCollectionChangedEventArgs e) {
            DataList<CustItemModel> _lst = sender as DataList<CustItemModel>;
            DataList<CustItemModel> _chgList = new DataList<CustItemModel>(_lst.GetChangeOnIgnore(IgnoreList).Where(w => w.RowID >= 0 && (w.RecordState == "I" || w.RecordState == "D")).ToList());

            __custUpdateList.AddRange(_chgList);
            __custUpdateList = __custUpdateList.Distinct().ToList();

            if (!_chgList.Where(w => w.RecordState == "I").Any())
                return;

            ActionType _at = ActionType.EDIT;
            PlaceActionType _pat = PlaceActionType.SEAT_CHANGE;

            if (__custUpdateList.Count() == 2)
                Check_ActionCodeProcess(_at.ToString(), new ModelBase() { bData = __custUpdateList.Select(s => s.CastWithPropertyNames<FloorPlanSeatModel>()).ToList(), bActionType = _at, bPageActionType = _pat }, ViewModelCode.PLACE);
            //else
            LoadData();

            __custUpdateList = new List<CustItemModel>();
        }

        private void RefreshTotalValue() {
            if (FloorPlanDataList == null) {
                TotalWinLossVal = 0;
                TotalWinVal = 0;
                TotalLossVal = 0;
                return;
            }

            TotalWinLossVal = -1 * (FloorPlanDataList.Where(w => w.wCompNo == UcCompanyVM.wCompNo).Sum(q => q.wCustWinLoss));
            TotalWinVal = FloorPlanDataList.Where(w => w.wCompNo == UcCompanyVM.wCompNo).Where(q => q.wCustWinLoss >= 0).Sum(q => q.wCustWinLoss);
            TotalLossVal = FloorPlanDataList.Where(w => w.wCompNo == UcCompanyVM.wCompNo).Where(q => q.wCustWinLoss < 0).Sum(q => q.wCustWinLoss);
            ToTalNumberOfCustomer = FloorPlanDataList.Where(w => w.wCompNo == UcCompanyVM.wCompNo).Sum(q => q.wCustCount);
        }

        //取得Line的設置
        private void GetLineStroke() {

            try {
                GetSysTable_ByItemCode_PlaceRp _rp = __repository.GetSysTable_ByItemCode_Place("PLACE_FLOOR_LINESTROKE_COLOR");
                if (_rp.wLst != null && _rp.wLst.Count() > 0) {
                    __lineStrokeColorResult = _rp.wLst.FirstOrDefault();
                    LineStrokeColorSelectObj = (Color)ColorConverter.ConvertFromString(__lineStrokeColorResult.wValue);
                }

                _rp = __repository.GetSysTable_ByItemCode_Place("PLACE_FLOOR_LINESTROKE_THICKNESS_LEVEL");
                if (_rp.wLst != null && _rp.wLst.Count() > 0) {
                    __lineStrokeThicknessLevelResult = _rp.wLst.FirstOrDefault();
                    LineStrokeThicknessLevel = Convert.ToInt16(__lineStrokeThicknessLevelResult.wValue);
                }
            } finally { }
        }


        private void OnDesignerCanvasLoadedCommand(object pParam) {
            if (pParam is DesignerCanvas) {
                DesignerCanvas _dc = pParam as DesignerCanvas;
                FloorPlanDesignerCanvas = _dc;
            }
        }

        private void OnBackgroundTouchCommand(object pParam) {
            FloorPlanOpacity = 1;
        }

        private void OnCustomerTouchUpCommand(object pParam) {
            if (pParam is CustItemModel) {
                CustItemModel _cim = pParam as CustItemModel;
                _cim.wIsCustomerMouseEnter = true;
                //x' = x cos θ + y sin θ
                //y' = -x sin θ + y cos θ
                PopupTop = _cim.wSeatTop;
                PopupLeft = _cim.wSeatLeft;
                PopupData = _cim;
            }
        }

        private void OnCustomerMouseEnterCommand(object pParam) {
            if (SysInfo.IsTouchDevice)
                return;

            if (pParam is CustItemModel) {
                CustItemModel _cim = pParam as CustItemModel;
                _cim.wIsCustomerMouseEnter = true;
                //x' = x cos θ + y sin θ
                //y' = -x sin θ + y cos θ
                PopupTop = _cim.wSeatTop;
                PopupLeft = _cim.wSeatLeft;
                PopupData = _cim;
            }
        }

        private void OnCustomerMouseLeaveCommand(object pParam) {
            if (SysInfo.IsTouchDevice)
                return;

            if (pParam is CustItemModel) {
                CustItemModel _cim = pParam as CustItemModel;
                _cim.wIsCustomerMouseEnter = false;
            }
        }

        private void OnPopupMouseEnterCommand(object pParam) {
            if (SysInfo.IsTouchDevice)
                return;

            if (pParam is CustItemModel) {
                CustItemModel _cim = pParam as CustItemModel;
                _cim.wIsPopupMouseEnter = true;
                //x' = x cos θ + y sin θ
                //y' = -x sin θ + y cos θ
                PopupTop = _cim.wSeatTop;
                PopupLeft = _cim.wSeatLeft;
                PopupData = _cim;
            }
        }

        private void OnPopupMouseLeaveCommand(object pParam) {
            if (SysInfo.IsTouchDevice)
                return;

            if (pParam is CustItemModel) {
                CustItemModel _cim = pParam as CustItemModel;
                _cim.wIsPopupMouseEnter = false;
            }
        }

        private async void OnEditCustomerCommand(object pParam) {
            //if (SysInfo.IsTouchDevice)
            //    return;

            if (pParam is CustItemModel) {
                CustItemModel _cim = pParam as CustItemModel;

                if (_cim != null) {
                    _cim.wShowPopup = false;

                    if (_cim.wCustWinLossTranRID > 0) {
                        ActionType _at = ActionType.EDIT;
                        PlaceActionType _pat = PlaceActionType.EDIT;

                        GetCustWinLossRp _rp = await __repository.GetCustWinLoss(_cim.wCustWinLossTranRID, LoginInfo.wLineGrp, "", 99999, 1);

                        if ((_rp.msg.ToUpper() == "OK" || _rp.msg == "") && _rp.wLst.FirstOrDefault() != null)
                            Check_ActionCodeProcess(_at.ToString(), new ModelBase() { bData = _rp.wLst.FirstOrDefault(), bActionType = _at, bPageActionType = _pat }, ViewModelCode.PLACE);
                    }
                }
            }
        }

        private void OnCloseCustomerPopupCommand(object pParam) {
            if (pParam is CustItemModel) {
                CustItemModel _cim = pParam as CustItemModel;

                if (_cim != null) {
                    _cim.wShowPopup = false;
                }
            }
        }

        private void OnNewCustWinLossCommand() {
            ActionType _at = ActionType.INSERT;
            PlaceActionType _pat = PlaceActionType.ENTER;
            Check_ActionCodeProcess(_at.ToString(), new ModelBase() { bData = NewCustWinLoss(null), bActionType = _at, bPageActionType = _pat }, ViewModelCode.PLACE);
        }

        private void OnCloseTableDetailsCommand(object pParam) {
            FloorPlanDragDropModel _fpddm = pParam as FloorPlanDragDropModel;
            if (_fpddm != null) {
                _fpddm.wShowDetails = false;
            }
        }

        private void OnRotateCommand(object pParam) {
            if (SysInfo.IsTouchDevice)
                return;

            if (pParam is FloorPlanDragDropModel) {
                FloorPlanDragDropModel _m = pParam as FloorPlanDragDropModel;
                _m.IsRotating = !_m.IsRotating;
            }
        }

        private void OnTouchMouseEnterCommand(object pParam) {
            if (pParam is FloorPlanDragDropModel) {
                FloorPlanDragDropModel _m = pParam as FloorPlanDragDropModel;
                _m.wShowDetails = true;
            }
        }

        private async void SaveData() {
            try {
                foreach (FloorPlanDragDropModel _item in FloorPlanDataList) {
                    _item.wRotation = _item.wRotation + _item.wDeltaRotation;
                    _item.wDeltaRotation = 0;
                }

                List<GetFloorPlanResult> _recordStateDataList = FloorPlanDataList.Select(s => s.CastWithPropertyNames<GetFloorPlanResult>()).ToList();
                // Dictionary<long, string> _recordStateOnIgnoreDataList = FloorPlanDataList.GetChangeOnIgnore(IgnoreList).ToDictionary(s => s.RowID, v => v.RecordState);//Task #28321,如果新增多過1張賭枱時, 平面圖會不能夠save
                List<Option> _recordStateOnIgnoreDataList = (from o in FloorPlanDataList.GetChangeOnIgnore(IgnoreList)
                                                             select new Option() { KeyID = o.RowID, Title = o.RecordState }).ToList();

                List<GetFloorPlanResult> _SetFloorPlanList = new List<GetFloorPlanResult>();
                foreach (var _item in _recordStateDataList) {
                    _item.wUpdBy = UpdateUserRid ?? 0;
                    _item.wRefRID = _item.wTableCodeIn;
                    List<CustItemModel> _modelList = FloorPlanDataList.FirstOrDefault(s => s.RowID == _item.RowID).wCustList.ToList();

                    //如果桌子沒拖動,不插入
                    if (_recordStateOnIgnoreDataList.Select(s => s.KeyID).Contains(_item.RowID)) {
                        _SetFloorPlanList.Add(new GetFloorPlanResult() {
                            wUpdBy = UpdateUserRid ?? 0,
                            RowID = _item.RowID,
                            wCageCodeIn = _item.wCageCodeIn,
                            wRefRID = _item.wTableCodeIn,
                            wCompNo = _item.wCompNo,
                            wType = _item.wType,
                            wName = _item.wName,
                            wLeft = _item.wLeft,
                            wTop = _item.wTop,
                            wRotation = _item.wRotation,
                            wStatus = _item.wStatus,
                            wWidth = _item.wWidth,
                            wHeight = _item.wHeight,
                            wSeatID = 0,
                            wSeatLeft = 0,
                            wSeatTop = 0,
                            RecordState = _recordStateOnIgnoreDataList.Where(r => r.KeyID == _item.RowID).Select(s => s.Title).FirstOrDefault()//[_item.RowID]
                        });
                    }


                    foreach (var _model in _modelList) {
                        //座位拖動了才加入
                        if (_model.wOrgSeatLeft != Convert.ToInt32(_model.wTextLeft) && _model.wOrgSeatTop != Convert.ToInt32(_model.wTextTop)) {
                            _SetFloorPlanList.Add(new GetFloorPlanResult() {
                                wUpdBy = UpdateUserRid ?? 0,
                                RowID = _item.RowID,
                                wRefRID = _item.wTableCodeIn,
                                wCompNo = _item.wCompNo,
                                wCageCodeIn = _item.wCageCodeIn,
                                wType = "PLACE_SEAT",
                                wName = _item.wName,
                                wLeft = _item.wLeft,
                                wTop = _item.wTop,
                                wRotation = _item.wRotation,
                                wStatus = _item.wStatus,
                                wWidth = _item.wWidth,
                                wHeight = _item.wHeight,
                                wSeatID = ((_model.wSeatID ?? 0) == 0) ? _model.wDisplayID : _model.wSeatID,
                                wSeatLeft = Convert.ToInt32(_model.wTextLeft),
                                wSeatTop = Convert.ToInt32(_model.wTextTop),
                                RecordState = "U"
                            });
                        }
                    }
                    //_item.wSeatLeft = FloorPlanDataList.FirstOrDefault(s => s.RowID == _item.RowID).wCustList.FirstOrDefault(c => c.wSeatID == (_item.wSeatID ?? 0)).wSeatLeft;
                    //_item.wSeatTop = FloorPlanDataList.FirstOrDefault(s => s.RowID == _item.RowID).wCustList.FirstOrDefault(c => c.wSeatID == (_item.wSeatID ?? 0)).wSeatTop;

                }

                if (_SetFloorPlanList.Count == 0) {
                    ShowMessage(DialogType.Caution, Lang.global_msgNoChange);
                    return;
                } else {
                    SetFloorPlanRp _u = await __repository.SetFloorPlan(_SetFloorPlanList);

                    if (_u.ErrCode == 0) {
                        LoadData();
                        ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgFail + _u.msg);
                    }
                }



            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            }
        }


        private void __ucCompanyVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (e.PropertyName == "wCompNo") {
                LoadData();
            }
        }


        private async void SaveLineSet(GetSysTable_ByItemCode_PlaceResult pResult) {

            //保存設置的Line
            List<GetSysTable_ByItemCode_PlaceResult> _SetData = new List<GetSysTable_ByItemCode_PlaceResult>();
            _SetData.Add(pResult);
            SetBaseRp _setBaseRp = await __repository.SetSysTable(_SetData, 'U');
            if (_setBaseRp.msg == "OK") {
                // ShowMessage(DialogType.Information, Lang.global_msgSuccess);
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgFail + _setBaseRp.msg);
            }
        }

        private GetCustWinLoss_PLACEResult NewCustWinLoss(GetRollTranInForPlaceByCageResult pRollTran) {
            GetCustWinLoss_PLACEResult _data = null;
            if (pRollTran != null) {
                _data = new GetCustWinLoss_PLACEResult() {
                    wCompNo = LoginInfo.wCompNo,
                    wCageCodeIn = LoginInfo.wCageCodeIn,
                    wAgentCodeIn = pRollTran.wAgentCodeIn,
                    wCustName = pRollTran.wCName,
                    wCurrCode = pRollTran.wCurrCode,
                    wChipCode = pRollTran.wChipCode,
                    wRollTranNo = pRollTran.wTranNo,
                    wStartTime = pRollTran.wInDateTime,
                    wRealStartTime = pRollTran.wInDateTime,
                    wAgentStaffName = pRollTran.wAgentStaffName,
                    wIsOperateTran = pRollTran.wIsOperateTran,
                    wOpAmount = pRollTran.wOpAmount,
                    wOperateTranDtlRID = pRollTran.wOperateTranDtlRID,
                    wOpRolling = pRollTran.wOpRolling,
                    wOpStatusOperate = pRollTran.wOpStatusOperate,
                    wOpStatusPlace = pRollTran.wOpStatusPlace,
                    wOpWinLoss = pRollTran.wOpWinLoss,
                    wRefNoBPlay = pRollTran.wRefNoBPlay,
                    wWinLoss = 0,
                    wStatus = 'O'
                };

                //如果有綁定營運, 設為營運類型
                if (!string.IsNullOrEmpty(pRollTran.wRefNoOperate)) {
                    _data.wOperateType = "OP";
                }
            } else {
                _data = new GetCustWinLoss_PLACEResult() {
                    wRollTranNo = "-1",
                    wCompNo = LoginInfo.wCompNo,
                    wCageCodeIn = LoginInfo.wCageCodeIn,
                    wStartTime = DateTime.UtcNow.AddHours(8),
                    wRealStartTime = DateTime.UtcNow.AddHours(8),
                    wWinLoss = 0,
                    wStatus = 'O'
                };
            }

            return _data;
        }

        void IDragableContainer.DragChild(object pObject) {
            FloorPlanOpacity = 0.8;
        }

        private void RegisterMessage() {
            Messenger.Default.Unregister<UpdateRowIDMessage>(this, OnUpdateRowIDMessage);
            Messenger.Default.Register<UpdateRowIDMessage>(this, OnUpdateRowIDMessage);

        }
        private void OnUpdateRowIDMessage(UpdateRowIDMessage pMsg) {
            if (pMsg.Type == Share.Global.Constants.SignalRCode.QuickTranRequest) { // && pMsg.RowIDLst.Contains(LoginInfo.wUserRid ?? 0)
                LoadData(true);
            }
        }
        #endregion private functions
    }
}