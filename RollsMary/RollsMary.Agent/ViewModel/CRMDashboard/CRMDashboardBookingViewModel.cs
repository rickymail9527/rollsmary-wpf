using GalaSoft.MvvmLight.Command;
using RollsMary.Agent.AgentService;
using RollsMary.Agent.Model;
using RollsMary.Agent.Service;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.ComponentModel;
using System.Globalization;
using System.Linq;
using System.Threading;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;
using System.Windows.Media;

namespace RollsMary.Agent.ViewModel.CRMDashboard {
    public class CRMDashboardBookingViewModel : MvvmObserver {
        private readonly IAgentRepository __repositoty;
        private readonly string __agentCodeIn;
        private bool __isInitial;
        private bool __isSorting;
        private string __sortRule;
        private SortDescription __sortDescription;
        private ListView __listView;


        #region PROPERTY
        private UcPagerViewModel __ucPagerVM;
        public UcPagerViewModel UcPagerVM {
            get {
                if (__ucPagerVM == null) {
                    __ucPagerVM = new UcPagerViewModel { PageSize = 20, PageNum = 1 };
                    __ucPagerVM.PropertyChanged += UcPagerVM_PropertyChanged;
                }

                return __ucPagerVM;
            }
        }

        private ObservableCollection<FilterModel> __filterLst;
        public ObservableCollection<FilterModel> FilterLst {
            get { return __filterLst ?? (__filterLst = new ObservableCollection<FilterModel>()); }
        }

        private ObservableCollection<GetCRMBookingSummaryForAgentResult> __bookingLst;
        public ObservableCollection<GetCRMBookingSummaryForAgentResult> BookingLst {
            get { return __bookingLst; }
            set { Set(() => BookingLst, ref __bookingLst, value); }
        }
        #endregion

        private ICommand __sortCommand;
        public ICommand SortCommand {
            get { return __sortCommand ?? (__sortCommand = new RelayCommand<object>(param => this.Sort(param))); }
        }

        private void Sort(object param) {
            if (param != null) {
                var listview = (ListView)param.GetType().GetProperty("ListView").GetValue(param);
                var propertyName = (string)param.GetType().GetProperty("PropertyName").GetValue(param);
                var direction = (ListSortDirection)param.GetType().GetProperty("Direction").GetValue(param);

                this.__isSorting = true;
                this.__sortRule = string.IsNullOrWhiteSpace(propertyName) ? null : $"{propertyName} {(direction == ListSortDirection.Ascending ? "ASC" : "DESC")}";
                this.__sortDescription = new SortDescription(propertyName, direction);
                this.__listView = listview;

                this.UcPagerVM.PageNum = 1;
            }
        }

        #region CONSTRUCTOR
        public CRMDashboardBookingViewModel(IAgentRepository pRepository, string pAgentCodeIn) {
            this.__repositoty = pRepository;
            this.__agentCodeIn = pAgentCodeIn;

            this.InitialDefaultFilter();
        }
        #endregion

        #region OVERRIDE
        public override void Set_ViewModel() {
            this.FunctionCd = ViewModelCode.BOOKINGLST;

            base.Set_ViewModel();
        }
        #endregion

        #region PROPERTY CHANGED
        private async void UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case nameof(__ucPagerVM.PageNum):
                    await this.LoadData();
                    break;
                default:
                    break;
            }
        }
        #endregion

        public void FilterButton_Click(object sender, RoutedEventArgs e) {
            this.OnSearchCommand();
        }

        public void OnSearchCommand() {
            this.UcPagerVM.PageNum = 1;
        }

        public void OpenBooking(GetCRMBookingSummaryForAgentResult result) {
            if (result != null) {
                if (string.Compare(result.wBookingSource, "CRM", true) == 0)
                    this.TryShowCRMBooking(result.wBookingType, result.wBookingRid);
            }
        }

        #region PRIVATE FUNTIONS
        private void InitialDefaultFilter() {
            this.FilterLst.Add(new FilterModel("DateType", FilterType.ComboBox, 0) { Title = Lang.wDateTime, Inorge = true, IsManual = false, StringFormat = string.Empty });
            this.FilterLst.Add(new FilterModel("DateRange", FilterType.Date, 1) { TitleWidth = 0, IsManual = false, DateType = DateType.Range });
            this.FilterLst.Add(new FilterModel("BookingType", FilterType.ComboBox, 2) { TitleWidth = 200, Title = Lang.txtType, StringFormat = "pBookingType=\"{0}\"" });
        }

        private async Task LoadData() {
            try {
                this.IsBusy = true;

                if (!this.__isInitial) {
                    await this.LoadDropDownData();
                    this.__isInitial = true;
                }

                await this.LoadBookingData(this.FilterLst.Where(item => !item.Inorge).Select(item => item.ToString()).ToArray());
            } catch (Exception e) {
                ShowMessage(DialogType.Error, string.Format("{0} {1}", "Get CRM Booking Lst", e.Message));
            } finally {
                this.IsBusy = false;
            }
        }

        private async Task LoadDropDownData() {
            ObservableCollection<Option> _dateTypeLst = null;
            ObservableCollection<Option> _bookingTypeLst = null;

            await Task.Factory.StartNew(() => {
                Parallel.Invoke(
                    () => _dateTypeLst = this.LoadDateTypeLst(),
                    () => _bookingTypeLst = this.LoadBookingTypeLst());
            });

            this.LoadDateTypeLstCallback(_dateTypeLst);
            this.LoadBookingTypeLstCallback(_bookingTypeLst);
        }

        private ObservableCollection<Option> LoadDateTypeLst() {
            return new ObservableCollection<Option>() {
                new Option { Title = Lang.wDebitDate, Key = "pDebitDtFrom=\"{0}\" pDebitDtTo=\"{1}\"" },
                new Option { Title = Lang.wExpTranDate, Key = "pExpTranDtFrom=\"{0}\" pExpTranDtTo=\"{1}\"" }
            };
        }

        private void LoadDateTypeLstCallback(IEnumerable<Option> dateTypeLst) {
            var filter = this.FilterLst.FirstOrDefault(item => item.Name == "DateType");
            if (filter != null) {
                filter.PropertyChanged += (sender, e) => {
                    switch (e.PropertyName) {
                        case nameof(filter.SelectedItem):
                            var f = this.FilterLst.FirstOrDefault(item => item.Name == "DateRange");
                            if (f != null)
                                f.StringFormat = filter.SelectedItem.Key;
                            break;
                        default:
                            break;
                    }
                };
                filter.ItemLst = dateTypeLst?.Any() != true ? new ObservableCollection<Option>() : new ObservableCollection<Option>(dateTypeLst);
                filter.SelectedItem = filter.ItemLst.FirstOrDefault();
            }
        }

        private ObservableCollection<Option> LoadBookingTypeLst() {
            return new ObservableCollection<Option> {
                new Option { Key = string.Empty, Title = string.Empty },
                new Option { Key = "ADDITIONALEXPENSES", Title = Lang.wAdditionalExp },
                new Option { Key = "AIRTICKET", Title = Lang.typeAIR_TICKET_Core },
                new Option { Key = "ROOM", Title = Lang.wHotelRoom },
                new Option { Key = "CHK_IN_SVC", Title = Lang.typeCHECK_IN_SERVICE_Core },
                new Option { Key = "FERRY", Title = Lang.wFerryTicket },
                new Option { Key = "HELI", Title = Lang.typeCRMHELICOPTER_Core },
                new Option { Key = "LEADING_SERVICE", Title = Lang.typeLEADINGSERVICE_Core },
                new Option { Key = "PickUp_SERVICE", Title = Lang.wPickupService },
                new Option { Key = "PP", Title = Lang.typePRIVATEPLANETICKET_Core },
                new Option { Key = "SHOWTICKET", Title = Lang.wShowTicket },
                new Option { Key = "TOUR", Title = Lang.wTourGuide },
                new Option { Key = "TRAVEL_PACKAGE", Title = Lang.wTravelPackage },
                new Option { Key = "Visa", Title = Lang.typeVISA_APPLICATION_Core },
                new Option { Key = "RESTAURANT", Title = Lang.typeBOOKINGRESTAURANT_Core }
            };
        }

        private void LoadBookingTypeLstCallback(IEnumerable<Option> bookingTypeLst) {
            var filter = this.FilterLst.FirstOrDefault(item => item.Name == "BookingType");
            if (filter != null) {
                filter.ItemLst = bookingTypeLst?.Any() != true ? new ObservableCollection<Option>() : new ObservableCollection<Option>(bookingTypeLst);
            }
        }

        private async Task LoadBookingData(string[] filter) {
            var _rp = await Task.Factory.StartNew(() => this.LoadBookingData(UcPagerVM.PageNum, UcPagerVM.PageSize, filter));
            var list = this.LoadDataCallback(_rp);

            if (this.__isSorting) {
                this.__isSorting = false;
                this.__listView.Items.SortDescriptions.Clear();
                this.__listView.Items.SortDescriptions.Add(this.__sortDescription);
            }

            if (list?.Length > 0) {
                BookingLst = new ObservableCollection<GetCRMBookingSummaryForAgentResult>(list);
                UcPagerVM.RecordCount = list.FirstOrDefault()?.wRecordCount ?? 0;
            } else {
                BookingLst = new ObservableCollection<GetCRMBookingSummaryForAgentResult>();
                UcPagerVM.RecordCount = 0;
            }
        }

        private GetCRMBookingSummaryForAgentRp LoadBookingData(int pPageNum, int pPageSize, string[] filters) {
            string pFilterXML = $"<Filter pAgentCodeIn=\"{this.__agentCodeIn}\" pSort=\"{this.__sortRule}\" {string.Join(" ", filters?.Where(filter => !string.IsNullOrWhiteSpace(filter)))} />";
            var _rt = new GetCRMBookingSummaryForAgentRt {
                pFilterXML = pFilterXML,
                bPageNum = pPageNum > 0 ? pPageNum : 1,
                bPageSize = pPageSize > 0 ? pPageSize : 20,
                bLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            return this.__repositoty.GetCRMBookingSummaryForAgent(_rt);
        }

        private GetCRMBookingSummaryForAgentResult[] LoadDataCallback(GetCRMBookingSummaryForAgentRp rp) {
            GetCRMBookingSummaryForAgentResult[] list = null;
            if (rp != null) {
                if (rp.msg == "OK") {
                    if (rp.wLst?.Length > 0) {
                        list = rp.wLst;
                    } else {
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, string.Format("{0} {1}", "Get Dept Request Room Lst", rp.msg));
                }
            }

            return list;
        }
        #endregion

        #region Open CRM Booking
        private void TryShowCRMBooking(string pBookingType, long pBookingRid) {
            switch (pBookingType?.ToLower()) {
                //其他消費 RefNo like 'D%'
                case "additionalexpenses":
                    this.TryShowRelatedView("CRM.Booking.dll", "CRM.Booking.View.AdditionalExpensesInfoDtlView", pBookingRid);
                    break;
                //機票預訂  RefNo like 'A%'
                case "airticket":
                    this.TryShowRelatedView("CRM.Booking.dll", "CRM.Booking.View.BookingAirTicketDtlView", pBookingRid);
                    break;
                //流動登機  RefNo like 'C%'
                case "chk_in_svc":
                    this.TryShowRelatedView("CRM.Booking.dll", "CRM.Booking.View.BookingCheckInDtlView", pBookingRid);
                    break;
                //船票訂務  RefNo like 'F%'
                case "ferry":
                    this.TryShowRelatedView("CRM.Booking.dll", "CRM.Booking.View.BookingFerryDtlView", pBookingRid);
                    break;
                //直升機票預訂  RefNo like 'L%'
                case "heli":
                    this.TryShowRelatedView("CRM.Booking.dll", "CRM.Booking.View.BookingHeliDtlView", pBookingRid);
                    break;
                //警察開路預訂  RefNo like 'E%'
                case "leading_service":
                    this.TryShowRelatedView("CRM.Booking.dll", "CRM.Booking.View.LeadingServiceDtlView", pBookingRid);
                    break;
                //機場貴賓服務  RefNo like 'U%'
                case "pickup_service":
                    this.TryShowRelatedView("CRM.Booking.dll", "CRM.Booking.View.PickupServiceDtlView", pBookingRid);
                    break;
                //私人飛機預訂  RefNo like 'P%'
                case "pp":
                    this.TryShowRelatedView("CRM.Booking.dll", "CRM.Booking.View.BookingPrivatePlaneDtlView", pBookingRid);
                    break;
                //餐廳預訂  RefNo like 'R'
                case "restaurant":
                    this.TryShowRelatedView("CRM.Booking.dll", "CRM.Booking.View.BookingRestaurantDtlView", pBookingRid);
                    break;
                //表演門票預訂  RefNo like 'S%'
                case "showticket":
                    this.TryShowRelatedView("CRM.Booking.dll", "CRM.Booking.View.BookingShowTicketDtlView", pBookingRid);
                    break;
                //導遊預訂  RefNo like 'G%'
                case "tour":
                    this.TryShowRelatedView("CRM.Booking.dll", "CRM.Booking.View.TourGuideDtlView", pBookingRid);
                    break;
                //旅遊套票  RefNo like 'K%'
                case "travel_package":
                    this.TryShowRelatedView("CRM.Booking.dll", "CRM.Booking.View.BookingTravelPackageDtlView", pBookingRid);
                    break;
                //簽證  RefNo like 'V%'
                case "visa":
                    this.TryShowRelatedView("CRM.Booking.dll", "CRM.Booking.View.BookingVisaApplicationDtlView", pBookingRid);
                    break;
                //房間預訂 eBookingRoom.RowID
                case "room":
                    this.TryShowRelatedView("CRM.Booking.dll", "CRM.Booking.View.RoomBookingDtlView", pBookingRid);
                    break;
                //酒店查詢
                default:
                    break;
            }
        }

        private void TryShowRelatedView(string assemblyName, string className, long rowId) {
            if (rowId > 0) {
                ModelBase _param = new ModelBase() { bActionType = ActionType.UPDATE, bFunctionCd = FunctionCd, bRowID = rowId };
                CreatePopup(assemblyName, className, "", _param, true, _param.bActionType);
            } else {
                ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
            }
        }
        #endregion
    }

    public class Ex_ScrollViewer {
        #region ScrollViewer滾動
        public static bool GetRaisePreviewMouseWheelEvent(DependencyObject obj) => (bool)obj.GetValue(RaisePreviewMouseWheelEventProperty);
        public static void SetRaisePreviewMouseWheelEvent(DependencyObject obj, bool value) => obj.SetValue(RaisePreviewMouseWheelEventProperty, value);
        public static readonly DependencyProperty RaisePreviewMouseWheelEventProperty = DependencyProperty.RegisterAttached("RaisePreviewMouseWheelEvent", typeof(bool), typeof(Ex_ScrollViewer), new FrameworkPropertyMetadata(false, (sender, e) => {
            var fe = sender as FrameworkElement;

            if (fe != null && (bool)e.NewValue) {
                fe.PreviewMouseWheel += OnPreviewMouseWheel;
            } else {
                fe.PreviewMouseWheel -= OnPreviewMouseWheel;
            }
        }));

        private static void OnPreviewMouseWheel(object sender, MouseWheelEventArgs e) {
            if (sender is ItemsControl || sender is ScrollViewer) {
                var s = sender as ScrollViewer;
                if (s == null || s.ScrollableHeight <= 0) {
                    var parentScrollViewer = GetParent<ScrollViewer>(sender as DependencyObject);

                    parentScrollViewer?.RaiseEvent(new MouseWheelEventArgs(e.MouseDevice, e.Timestamp, e.Delta) {
                        RoutedEvent = UIElement.MouseWheelEvent,
                        Source = sender
                    });
                }
            }
        }

        private static T GetParent<T>(DependencyObject obj) where T : FrameworkElement {
            if (obj == null) return null;

            var parent = VisualTreeHelper.GetParent(obj);
            var TParent = parent as T;

            return parent == null ? null : (TParent != null ? TParent : GetParent<T>(parent));
        }
        #endregion
    }

    public class Ex_Calendar {
        #region 選擇日期后，光標自動到輸入框最後
        public static bool GetAutoSetCursorPosition(DependencyObject obj) => (bool)obj.GetValue(AutoSetCursorPositionProperty);
        public static void SetAutoSetCursorPosition(DependencyObject obj, bool value) => obj.SetValue(AutoSetCursorPositionProperty, value);
        public static readonly DependencyProperty AutoSetCursorPositionProperty = DependencyProperty.RegisterAttached("AutoSetCursorPosition", typeof(bool), typeof(Ex_Calendar), new FrameworkPropertyMetadata((sender, e) => {
            var dp = sender as DatePicker;
            if (dp != null) {
                if ((bool)e.NewValue) {
                    dp.SelectedDateChanged += OnSelectedDateChanged;
                } else {
                    dp.SelectedDateChanged -= OnSelectedDateChanged;
                }
            }
        }));

        private static void OnSelectedDateChanged(object sender, SelectionChangedEventArgs e) {
            var dp = sender as DatePicker;
            var tb = dp?.Template.FindName("PART_TextBox", dp) as TextBox;
            tb?.Dispatcher.BeginInvoke(new Action(() => tb.SelectionStart = tb.Text.Length));
        }
        #endregion

        #region 日期格式
        public static string GetStringFormat(DependencyObject obj) => (string)obj.GetValue(StringFormatProperty);
        public static void SetStringFormat(DependencyObject obj, string value) => obj.SetValue(StringFormatProperty, value);
        public static readonly DependencyProperty StringFormatProperty = DependencyProperty.RegisterAttached("StringFormat", typeof(string), typeof(Ex_Calendar), new FrameworkPropertyMetadata((sender, e) => {
            var newValue = (string)e.NewValue;
            if (!string.IsNullOrWhiteSpace(newValue)) {
                Thread.CurrentThread.CurrentCulture = (CultureInfo)Thread.CurrentThread.CurrentCulture.Clone();
                Thread.CurrentThread.CurrentCulture.DateTimeFormat.ShortDatePattern = newValue;
            }
        }));
        #endregion
    }
}