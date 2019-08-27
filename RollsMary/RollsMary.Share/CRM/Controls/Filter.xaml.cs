using GalaSoft.MvvmLight.Command;
using RollsMary.Share.Models;
using System;
using System.Collections;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.ComponentModel;
using System.Linq;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;
using WpfControls.Editors;

namespace RollsMary.Share.CRM.Controls {
    public sealed class Filter : DependencyObject {
        public event Action<FilterItem> FilterRemoved;

        private ICommand __removeFilterCommand;
        public ICommand RemoveFilterCommand {
            get {
                return __removeFilterCommand ?? (__removeFilterCommand = new RelayCommand<FilterItem>(item => {
                    this.FilterLst.Remove(item);
                    this.FilterRemoved?.Invoke(item);
                }));
            }
        }

        public ObservableCollection<FilterItem> FilterLst { get; } = new ObservableCollection<FilterItem>();

        public FilterItem this[string name] => this.FilterLst.FirstOrDefault(item => item.Name == name);

        public string FilterString => string.Join("  ", this.FilterLst.Select(item => item.ToTitleString()).Where(item => !string.IsNullOrWhiteSpace(item)));

        public static readonly DependencyProperty IsDropDownOpenProperty = DependencyProperty.Register("IsDropDownOpen", typeof(bool), typeof(Filter), new FrameworkPropertyMetadata((sender, e) => {

        }));
        public bool IsDropDownOpen {
            get { return (bool)this.GetValue(IsDropDownOpenProperty); }
            set { this.SetValue(IsDropDownOpenProperty, value); }
        }
    }

    public abstract class FilterItem : DependencyObject, INotifyPropertyChanged {
        public string StringFormat { get; set; }
        public abstract string ToTitleString();
        public abstract void Clearup();


        public event PropertyChangedEventHandler PropertyChanged;
        /// <summary>
        /// 
        /// </summary>
        /// <param name="name">名稱</param>
        /// <param name="isManual">系統默認，還是Usr自選</param>
        /// <param name="sort">排序規則</param>
        public FilterItem(string name, int sort, bool isManual = false) {
            this.Name = name;
            this.IsManual = isManual;
            this.Sort = sort;
        }

        // 是否忽略此條件
        public bool Ignore { get; set; }
        // Filter是系統默認，還是Usr自選
        public bool IsManual { get; }
        // Filter名稱
        public string Name { get; }
        // 排序規則
        public int Sort { get; }
        public bool IsNull => string.IsNullOrWhiteSpace(this.ToString());

        // 是否可用
        public static readonly DependencyProperty IsEnabledProperty = DependencyProperty.Register(nameof(IsEnabled), typeof(bool), typeof(FilterItem), new FrameworkPropertyMetadata(true));
        public bool IsEnabled {
            get { return (bool)this.GetValue(IsEnabledProperty); }
            set { this.SetValue(IsEnabledProperty, value); }
        }

        // Filter名稱
        public static readonly DependencyProperty TitleProperty = DependencyProperty.Register(nameof(Title), typeof(string), typeof(FilterItem));
        public string Title {
            get { return (string)this.GetValue(TitleProperty); }
            set { this.SetValue(TitleProperty, value); }
        }

        // 名稱寬度
        public static readonly DependencyProperty TitleWidthProperty = DependencyProperty.Register(nameof(TitleWidth), typeof(double), typeof(FilterItem), new FrameworkPropertyMetadata(100.0));
        public double TitleWidth {
            get { return (double)this.GetValue(TitleWidthProperty); }
            set { this.SetValue(TitleWidthProperty, value); }
        }

        // 是否允許為空
        public static readonly DependencyProperty AllowNullProeprty = DependencyProperty.Register(nameof(AllowNull), typeof(bool), typeof(FilterItem), new FrameworkPropertyMetadata(true));
        public bool AllowNull {
            get { return (bool)this.GetValue(AllowNullProeprty); }
            set { this.SetValue(AllowNullProeprty, value); }
        }

        public void NotifyPropertyChanged(string propertyName) {
            this.PropertyChanged?.Invoke(this, new PropertyChangedEventArgs(propertyName));
        }
    }

    #region TextBox
    public class TextBoxFilterItem : FilterItem {
        public static readonly DependencyProperty TextProperty = DependencyProperty.Register(nameof(Text), typeof(string), typeof(TextBoxFilterItem), new FrameworkPropertyMetadata((sender, e) => {
            var _item = sender as TextBoxFilterItem;
            _item.NotifyPropertyChanged(nameof(Text));
        }));
        public string Text {
            get { return (string)this.GetValue(TextProperty); }
            set { this.SetValue(TextProperty, value); }
        }

        public TextBoxFilterItem(string name, int sort, bool isManual = false) : base(name, sort, isManual) { }

        public override void Clearup() {
            this.Text = null;
        }

        public override string ToTitleString() {
            return Ignore ? string.Empty : string.IsNullOrWhiteSpace(this.Text) ? null : $"{this.Title}：{this.Text}";
        }

        public override string ToString() {
            return Ignore ? string.Empty : string.IsNullOrWhiteSpace(this.Text) ? null : string.Format(this.StringFormat, this.Text);
        }
    }
    #endregion

    #region AutoCompleteTextBox
    public class AutoCompleteTextBoxFilterItem : FilterItem {
        public static readonly DependencyProperty OptionTypeProperty = DependencyProperty.Register(nameof(OptionType), typeof(OptionType), typeof(AutoCompleteTextBoxFilterItem));
        public OptionType OptionType {
            get { return (OptionType)this.GetValue(OptionTypeProperty); }
            set { this.SetValue(OptionTypeProperty, value); }
        }

        public event Action<AutoCompleteTextBoxFilterItem> LostFocus;

        private Func<Option, string, bool> __predicate;
        public Func<Option, string, bool> Predicate {
            get { return __predicate; }
            set {
                __predicate = value;
                this.SetValue(ItemsProviderProperty, new OptionSuggestionProvider<Option>(this.ItemsSource, value));
            }
        }

        public static readonly DependencyProperty TextProperty = DependencyProperty.Register(nameof(Text), typeof(string), typeof(AutoCompleteTextBoxFilterItem), new FrameworkPropertyMetadata((sender, e) => {
            var _item = sender as AutoCompleteTextBoxFilterItem;
            _item.NotifyPropertyChanged(nameof(Text));
        }));
        public string Text {
            get { return (string)this.GetValue(TextProperty); }
            set { this.SetValue(TextProperty, value); }
        }

        public static readonly DependencyProperty SelectedItemProperty = DependencyProperty.Register(nameof(SelectedItem), typeof(Option), typeof(AutoCompleteTextBoxFilterItem), new FrameworkPropertyMetadata((sender, e) => {
            var _item = sender as AutoCompleteTextBoxFilterItem;
            _item.NotifyPropertyChanged(nameof(SelectedItem));
        }));
        public Option SelectedItem {
            get { return (Option)this.GetValue(SelectedItemProperty); }
            set { this.SetValue(SelectedItemProperty, value); }
        }

        public static readonly DependencyProperty ItemsSourceProperty = DependencyProperty.Register(nameof(ItemsSource), typeof(IEnumerable<Option>), typeof(AutoCompleteTextBoxFilterItem), new PropertyMetadata((sender, e) => {
            var _item = sender as AutoCompleteTextBoxFilterItem;
            var _lst = e.NewValue as IEnumerable<Option>;
            _item.SetValue(ItemsProviderProperty, new OptionSuggestionProvider<Option>(_lst, _item.Predicate));
        }));
        public IEnumerable<Option> ItemsSource {
            get { return (IEnumerable<Option>)this.GetValue(ItemsSourceProperty); }
            set { this.SetValue(ItemsSourceProperty, value); }
        }

        public ISuggestionProvider ItemsProvider => (ISuggestionProvider)this.GetValue(ItemsProviderProperty);
        public static readonly DependencyProperty ItemsProviderProperty = DependencyProperty.Register(nameof(ItemsProvider), typeof(ISuggestionProvider), typeof(AutoCompleteTextBoxFilterItem));

        public AutoCompleteTextBoxFilterItem(string name, int sort, bool isManual = false) : base(name, sort, isManual) { }

        public override void Clearup() {
            this.SelectedItem = null;
        }

        public override string ToTitleString() {
            return Ignore ? string.Empty : string.IsNullOrWhiteSpace(this.SelectedItem?.Title) ? null : $"{this.Title}：{this.SelectedItem.Title}";
        }

        public override string ToString() {
            return Ignore ? string.Empty : string.IsNullOrWhiteSpace(this.SelectedItem?.Key) ? null : string.Format(this.StringFormat, this.OptionType == OptionType.Key ? this.SelectedItem?.Key : this.SelectedItem?.KeyID.ToString());
        }

        public void SelectedItemChanged(string text) {
            if (!string.IsNullOrWhiteSpace(text) && this.SelectedItem == null) {
                this.SelectedItem = this.ItemsSource?.FirstOrDefault(item => Predicate?.Invoke(item, text) == true);
            }

            this.LostFocus?.Invoke(this);
        }

        class OptionSuggestionProvider<T> : ISuggestionProvider {
            private IEnumerable<T> __itemsSource;
            private Func<T, string, bool> __predicate;

            public OptionSuggestionProvider(IEnumerable<T> itemsSource, Func<T, string, bool> predicate) {
                this.__itemsSource = itemsSource;
                this.__predicate = predicate;
            }

            public IEnumerable GetSuggestions(string filter, string paramIn) {
                if (string.IsNullOrWhiteSpace(filter))
                    return this.__itemsSource;
                else
                    return this.__itemsSource?.Where(item => __predicate?.Invoke(item, filter) == true).ToArray();
            }
        }
    }
    #endregion

    #region ComboBox
    public class ComboBoxFilterItem : FilterItem {
        // 輸出Option取值
        public static readonly DependencyProperty OptionTypeProperty = DependencyProperty.Register(nameof(OptionType), typeof(OptionType), typeof(ComboBoxFilterItem));
        public OptionType OptionType {
            get { return (OptionType)this.GetValue(OptionTypeProperty); }
            set { this.SetValue(OptionTypeProperty, value); }
        }

        public static readonly DependencyProperty ItemsSourceProperty = DependencyProperty.Register(nameof(ItemsSource), typeof(IEnumerable<Option>), typeof(ComboBoxFilterItem));
        public IEnumerable<Option> ItemsSource {
            get { return (IEnumerable<Option>)this.GetValue(ItemsSourceProperty); }
            set { this.SetValue(ItemsSourceProperty, value); }
        }

        public static readonly DependencyProperty SelectedItemProperty = DependencyProperty.Register(nameof(SelectedItem), typeof(Option), typeof(ComboBoxFilterItem), new FrameworkPropertyMetadata((sender, e) => {
            var _item = sender as ComboBoxFilterItem;
            _item.NotifyPropertyChanged(nameof(SelectedItem));
        }));
        public Option SelectedItem {
            get { return (Option)this.GetValue(SelectedItemProperty); }
            set { this.SetValue(SelectedItemProperty, value); }
        }

        public ComboBoxFilterItem(string name, int sort, bool isManual = false) : base(name, sort, isManual) { }

        public override void Clearup() {
            this.SelectedItem = null;
        }

        public override string ToTitleString() {
            return Ignore ? string.Empty : string.IsNullOrWhiteSpace(this.SelectedItem?.Title) ? null : $"{this.Title}：{this.SelectedItem.Title}";
        }

        public override string ToString() {
            return Ignore ? string.Empty : string.IsNullOrWhiteSpace(this.SelectedItem?.Key) ? null : string.Format(this.StringFormat, this.OptionType == OptionType.Key ? this.SelectedItem?.Key : this.SelectedItem?.KeyID.ToString());
        }
    }

    public enum OptionType {
        Key,
        KeyID
    }
    #endregion

    #region 日期
    public class DateFilterItem : FilterItem {
        // 日期輸出格式
        public string DateFormat { get; set; }

        // 日曆類型
        public static readonly DependencyProperty DisplayModeProperty = DependencyProperty.Register(nameof(DisplayMode), typeof(CalendarMode), typeof(DateFilterItem), new FrameworkPropertyMetadata(CalendarMode.Month));
        public CalendarMode DisplayMode {
            get { return (CalendarMode)this.GetValue(DisplayModeProperty); }
            set { this.SetValue(DisplayModeProperty, value); }
        }

        // 新/舊曆
        public static readonly DependencyProperty IsChineseCalendarProperty = DependencyProperty.Register(nameof(IsChineseCalendar), typeof(bool), typeof(DateFilterItem), new FrameworkPropertyMetadata(false));
        public bool IsChineseCalendar {
            get { return (bool)this.GetValue(IsChineseCalendarProperty); }
            set { this.SetValue(IsChineseCalendarProperty, value); }
        }

        public static readonly DependencyProperty IsChineseFormatProperty = DependencyProperty.Register(nameof(IsChineseFormat), typeof(bool), typeof(DateFilterItem), new FrameworkPropertyMetadata(false));
        public bool IsChineseFormat {
            get { return (bool)this.GetValue(IsChineseFormatProperty); }
            set { this.SetValue(IsChineseFormatProperty, value); }
        }

        // 單日期
        public static readonly DependencyProperty SelectedDateProperty = DependencyProperty.Register(nameof(SelectedDate), typeof(DateTime?), typeof(DateFilterItem), new FrameworkPropertyMetadata((sender, e) => {
            var _item = sender as DateFilterItem;
            _item.NotifyPropertyChanged(nameof(SelectedDate));
        }));
        public DateTime? SelectedDate {
            get { return (DateTime?)this.GetValue(SelectedDateProperty); }
            set { this.SetValue(SelectedDateProperty, value); }
        }

        public DateFilterItem(string name, int sort, bool isManual = false) : base(name, sort, isManual) {
            this.DateFormat = "yyyy-MM-dd";
        }

        public override void Clearup() {
            this.SelectedDate = null;
        }

        public override string ToTitleString() {
            return Ignore ? string.Empty : this.SelectedDate == null ? null : $"{this.Title}：{this.SelectedDate?.ToString(this.DateFormat)}";
        }

        public override string ToString() {
            return Ignore ? string.Empty : this.SelectedDate == null ? null : string.Format(this.StringFormat, this.SelectedDate?.ToString(this.DateFormat));
        }
    }
    #endregion

    #region 日期範圍
    public class DateRangeFilterItem : FilterItem {
        // 日期輸出格式
        public string DateFormat { get; set; }

        // 日曆類型
        public static readonly DependencyProperty DisplayModeProperty = DependencyProperty.Register(nameof(DisplayMode), typeof(CalendarMode), typeof(DateRangeFilterItem), new FrameworkPropertyMetadata(CalendarMode.Month));
        public CalendarMode DisplayMode {
            get { return (CalendarMode)this.GetValue(DisplayModeProperty); }
            set { this.SetValue(DisplayModeProperty, value); }
        }

        // 新/舊曆
        public static readonly DependencyProperty IsChineseCalendarProperty = DependencyProperty.Register(nameof(IsChineseCalendar), typeof(bool), typeof(DateRangeFilterItem), new FrameworkPropertyMetadata(false));
        public bool IsChineseCalendar {
            get { return (bool)this.GetValue(IsChineseCalendarProperty); }
            set { this.SetValue(IsChineseCalendarProperty, value); }
        }

        public static readonly DependencyProperty IsChineseFormatProperty = DependencyProperty.Register(nameof(IsChineseFormat), typeof(bool), typeof(DateRangeFilterItem), new FrameworkPropertyMetadata(false));
        public bool IsChineseFormat {
            get { return (bool)this.GetValue(IsChineseFormatProperty); }
            set { this.SetValue(IsChineseFormatProperty, value); }
        }

        public static readonly DependencyProperty IsStartDateReadOnlyProperty = DependencyProperty.Register(nameof(IsStartDateReadOnly), typeof(bool), typeof(DateRangeFilterItem), new FrameworkPropertyMetadata(false));
        public bool IsStartDateReadOnly {
            get { return (bool)this.GetValue(IsStartDateReadOnlyProperty); }
            set { this.SetValue(IsStartDateReadOnlyProperty, value); }
        }

        // 開始日期
        public static readonly DependencyProperty StartDateProperty = DependencyProperty.Register(nameof(StartDate), typeof(DateTime?), typeof(DateRangeFilterItem), new FrameworkPropertyMetadata((sender, e) => {
            var _item = sender as DateRangeFilterItem;
            var _newValue = (DateTime?)e.NewValue;
            if (_newValue.HasValue) {
                if (_item.EndDate.HasValue && _item.EndDate.Value < _newValue.Value)
                    _item.EndDate = _newValue;
            }

            _item.NotifyPropertyChanged(nameof(StartDate));
        }));
        public DateTime? StartDate {
            get { return (DateTime?)this.GetValue(StartDateProperty); }
            set { this.SetValue(StartDateProperty, value); }
        }

        public static readonly DependencyProperty IsEndDateReadOnlyProperty = DependencyProperty.Register(nameof(IsEndDateReadOnly), typeof(bool), typeof(DateRangeFilterItem), new FrameworkPropertyMetadata(false));
        public bool IsEndDateReadOnly {
            get { return (bool)this.GetValue(IsEndDateReadOnlyProperty); }
            set { this.SetValue(IsEndDateReadOnlyProperty, value); }
        }

        // 結束日期
        public static readonly DependencyProperty EndDateProperty = DependencyProperty.Register(nameof(EndDate), typeof(DateTime?), typeof(DateRangeFilterItem), new FrameworkPropertyMetadata((sender, e) => {
            var _item = sender as DateRangeFilterItem;
            var _newValue = (DateTime?)e.NewValue;
            if (_newValue.HasValue) {
                if (_item.StartDate.HasValue && _item.StartDate.Value > _newValue.Value)
                    _item.StartDate = _newValue;
            }

            _item.NotifyPropertyChanged(nameof(EndDate));
        }));
        public DateTime? EndDate {
            get { return (DateTime?)this.GetValue(EndDateProperty); }
            set { this.SetValue(EndDateProperty, value); }
        }

        // 兩個日期之間顯示的文字
        public static readonly DependencyProperty RangeTitleProperty = DependencyProperty.Register(nameof(RangeTitle), typeof(string), typeof(DateRangeFilterItem), new FrameworkPropertyMetadata("——"));
        public string RangeTitle {
            get { return (string)this.GetValue(RangeTitleProperty); }
            set { this.SetValue(RangeTitleProperty, value); }
        }

        public DateRangeFilterItem(string name, int sort, bool isManual = false) : base(name, sort, isManual) {
            this.DateFormat = "yyyy-MM-dd";
        }

        public override void Clearup() {
            this.StartDate = null;
            this.EndDate = null;
        }

        public override string ToTitleString() {
            return Ignore ? string.Empty : this.StartDate == null && this.EndDate == null ? null : $"{this.Title}：{this.StartDate?.ToString(this.DateFormat)} {(this.StartDate != null && this.EndDate != null ? " —— " : "")} {this.EndDate?.ToString(this.DateFormat)}";
        }

        public override string ToString() {
            return Ignore ? string.Empty : this.StartDate == null && this.EndDate == null ? null : string.Format(this.StringFormat, this.StartDate?.ToString(this.DateFormat), this.EndDate?.ToString(this.DateFormat));
        }
    }
    #endregion

    #region ToggleButton
    public class ToggleButtonFilterItem : FilterItem {
        public static readonly DependencyProperty IsCheckedProperty = DependencyProperty.Register(nameof(IsChecked), typeof(bool), typeof(ToggleButtonFilterItem), new FrameworkPropertyMetadata((sender, e) => {
            var _item = sender as ToggleButtonFilterItem;
            _item.NotifyPropertyChanged(nameof(IsChecked));
        }));
        public bool IsChecked {
            get { return (bool)this.GetValue(IsCheckedProperty); }
            set { this.SetValue(IsCheckedProperty, value); }
        }

        public ToggleButtonFilterItem(string name, int sort, bool isManual = false) : base(name, sort, isManual) { }

        public override void Clearup() {
            this.IsChecked = false;
        }

        public override string ToTitleString() {
            return Ignore ? string.Empty : $"{this.Title}：{(this.IsChecked ? 'Y' : 'N')}";
        }

        public override string ToString() {
            return Ignore ? string.Empty : string.Format(this.StringFormat, this.IsChecked ? 'Y' : 'N');
        }
    }
    #endregion
}
