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
    public sealed class Filter {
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
    }

    public sealed class FilterItem : DependencyObject, INotifyPropertyChanged {
        public event PropertyChangedEventHandler PropertyChanged;
        /// <summary>
        /// 
        /// </summary>
        /// <param name="name">名稱</param>
        /// <param name="filterType">類型</param>
        /// <param name="isManual">系統默認，還是Usr自選</param>
        /// <param name="sort">排序規則</param>
        public FilterItem(string name, FilterType filterType, int sort, bool isManual = false) {
            this.Name = name;
            this.FilterType = filterType;
            this.IsManual = isManual;
            this.Sort = sort;
        }

        // 是否忽略此條件
        public bool Inorge { get; set; }
        // Filter是系統默認，還是Usr自選
        public bool IsManual { get; }
        // Filter名稱
        public string Name { get; }
        // 排序規則
        public int Sort { get; }
        // Filter類型
        public FilterType FilterType { get; }

        public bool IsNull => string.IsNullOrWhiteSpace(this.ToString());

        // Filter名稱
        public string Title {
            get { return (string)this.GetValue(TitleProperty); }
            set { this.SetValue(TitleProperty, value); }
        }
        public static readonly DependencyProperty TitleProperty = DependencyProperty.Register("Title", typeof(string), typeof(FilterItem));

        #region TextBox
        public string Text {
            get { return (string)this.GetValue(TextProperty); }
            set { this.SetValue(TextProperty, value); }
        }
        public static readonly DependencyProperty TextProperty = DependencyProperty.Register("Text", typeof(string), typeof(FilterItem), new FrameworkPropertyMetadata((sender, e) => {
            var _item = sender as FilterItem;
            _item.PropertyChanged?.Invoke(_item, new PropertyChangedEventArgs(nameof(Text)));
        }));
        #endregion

        #region DatePicker
        public DateType DateType {
            get { return (DateType)this.GetValue(DateTypeProperty); }
            set { this.SetValue(DateTypeProperty, value); }
        }
        public static readonly DependencyProperty DateTypeProperty = DependencyProperty.Register("DateType", typeof(DateType), typeof(FilterItem));

        // 日曆類型
        public CalendarMode DisplayMode {
            get { return (CalendarMode)this.GetValue(DisplayModeProperty); }
            set { this.SetValue(DisplayModeProperty, value); }
        }
        public static readonly DependencyProperty DisplayModeProperty = DependencyProperty.Register("DisplayMode", typeof(CalendarMode), typeof(FilterItem), new FrameworkPropertyMetadata(CalendarMode.Month));

        // 新/舊曆
        public bool IsChineseCalendar {
            get { return (bool)this.GetValue(IsChineseCalendarProperty); }
            set { this.SetValue(IsChineseCalendarProperty, value); }
        }
        public static readonly DependencyProperty IsChineseCalendarProperty = DependencyProperty.Register("IsChineseCalendar", typeof(bool), typeof(FilterItem), new FrameworkPropertyMetadata(false));

        // 單日期
        public DateTime? SelectedDate {
            get { return (DateTime?)this.GetValue(SelectedDateProperty); }
            set { this.SetValue(SelectedDateProperty, value); }
        }
        public static readonly DependencyProperty SelectedDateProperty = DependencyProperty.Register("SelectedDate", typeof(DateTime?), typeof(FilterItem), new FrameworkPropertyMetadata((sender, e) => {
            var _item = sender as FilterItem;
            _item.PropertyChanged?.Invoke(_item, new PropertyChangedEventArgs(nameof(SelectedDate)));
        }));

        // 日期範圍
        public DateTime? StartDate {
            get { return (DateTime?)this.GetValue(StartDateProperty); }
            set { this.SetValue(StartDateProperty, value); }
        }
        public static readonly DependencyProperty StartDateProperty = DependencyProperty.Register("StartDate", typeof(DateTime?), typeof(FilterItem), new FrameworkPropertyMetadata((sender, e) => {
            var _item = sender as FilterItem;
            _item.PropertyChanged?.Invoke(_item, new PropertyChangedEventArgs(nameof(StartDate)));
        }));

        public DateTime? EndDate {
            get { return (DateTime?)this.GetValue(EndDateProperty); }
            set { this.SetValue(EndDateProperty, value); }
        }
        public static readonly DependencyProperty EndDateProperty = DependencyProperty.Register("EndDate", typeof(DateTime?), typeof(FilterItem), new FrameworkPropertyMetadata((sender, e) => {
            var _item = sender as FilterItem;
            _item.PropertyChanged?.Invoke(_item, new PropertyChangedEventArgs(nameof(EndDate)));
        }));
        #endregion

        #region ComboBox
        public OptionType OptionType {
            get { return (OptionType)this.GetValue(OptionTypeProperty); }
            set { this.SetValue(OptionTypeProperty, value); }
        }
        public static readonly DependencyProperty OptionTypeProperty = DependencyProperty.Register("OptionType", typeof(OptionType), typeof(FilterItem));

        public IEnumerable<Option> ItemsSource {
            get { return (IEnumerable<Option>)this.GetValue(ItemsSourceProperty); }
            set { this.SetValue(ItemsSourceProperty, value); }
        }
        public static readonly DependencyProperty ItemsSourceProperty = DependencyProperty.Register("ItemsSource", typeof(IEnumerable<Option>), typeof(FilterItem), new PropertyMetadata((sender, e) => {
            var _item = sender as FilterItem;
            var _lst = e.NewValue as IEnumerable<Option>;
            if (_item.FilterType == FilterType.AutoCompleteTextBox)
                _item.SetValue(ItemsProviderProperty, new OptionSuggestionProvider<Option>(_lst, _item.Predicate));
        }));

        public Option SelectedItem {
            get { return (Option)this.GetValue(SelectedItemProperty); }
            set { this.SetValue(SelectedItemProperty, value); }
        }
        public static readonly DependencyProperty SelectedItemProperty = DependencyProperty.Register("SelectedItem", typeof(Option), typeof(FilterItem), new FrameworkPropertyMetadata((sender, e) => {
            var _item = sender as FilterItem;
            _item.PropertyChanged?.Invoke(_item, new PropertyChangedEventArgs(nameof(SelectedItem)));
        }));
        #endregion

        #region AutoCompleteTextBox
        private Func<Option, bool> __predicate;
        public Func<Option, bool> Predicate {
            get { return __predicate; }
            set {
                __predicate = value;
                if (this.FilterType == FilterType.AutoCompleteTextBox)
                    this.SetValue(ItemsProviderProperty, new OptionSuggestionProvider<Option>(this.ItemsSource, value));
            }
        }

        public ISuggestionProvider ItemsProvider => (ISuggestionProvider)this.GetValue(ItemsProviderProperty);
        public static readonly DependencyProperty ItemsProviderProperty = DependencyProperty.Register("ItemsProvider", typeof(ISuggestionProvider), typeof(FilterItem));
        #endregion

        #region Override ToString
        public string StringFormat { get; set; }

        public override string ToString() {
            string _result = string.Empty;
            if (!Inorge) {
                switch (this.FilterType) {
                    case FilterType.TextBox:
                        _result = string.IsNullOrWhiteSpace(this.Text) ? null : string.Format(this.StringFormat, this.Text);
                        break;
                    case FilterType.ComboBox:
                        _result = string.IsNullOrWhiteSpace(this.SelectedItem?.Key) ? null : string.Format(this.StringFormat, this.OptionType == OptionType.Key ? this.SelectedItem?.Key : this.SelectedItem?.KeyID.ToString());
                        break;
                    case FilterType.Date:
                        string dateFormat = "yyyy-MM-dd";
                        if (this.DateType == DateType.Day)
                            _result = this.SelectedDate == null ? null : string.Format(this.StringFormat, this.SelectedDate?.ToString(dateFormat));
                        else if (this.DateType == DateType.Range)
                            _result = this.StartDate == null && this.EndDate == null ? null : string.Format(this.StringFormat, this.StartDate?.ToString(dateFormat), this.EndDate?.ToString(dateFormat));
                        break;
                    case FilterType.AutoCompleteTextBox:
                        _result = string.IsNullOrWhiteSpace(this.SelectedItem?.Key) ? null : string.Format(this.StringFormat, this.OptionType == OptionType.Key ? this.SelectedItem?.Key : this.SelectedItem?.KeyID.ToString());
                        break;
                    default:
                        break;
                }
            }

            return _result;
        }

        internal string ToTitleString() {
            string _result = string.Empty;
            if (!Inorge) {
                switch (this.FilterType) {
                    case FilterType.TextBox:
                        _result = string.IsNullOrWhiteSpace(this.Text) ? null : $"{this.Title}：{this.Text}";
                        break;
                    case FilterType.ComboBox:
                        _result = string.IsNullOrWhiteSpace(this.SelectedItem?.Title) ? null : $"{this.Title}：{this.SelectedItem.Title}";
                        break;
                    case FilterType.Date:
                        string dateFormat = "yyyy-MM-dd";
                        if (this.DateType == DateType.Day)
                            _result = this.SelectedDate == null ? null : $"{this.Title}：{this.SelectedDate?.ToString(dateFormat)}";
                        else if (this.DateType == DateType.Range)
                            _result = this.StartDate == null && this.EndDate == null ? null : $"{this.Title}：{this.StartDate?.ToString(dateFormat)} - {this.EndDate?.ToString(dateFormat)}";
                        break;
                    case FilterType.AutoCompleteTextBox:
                        _result = string.IsNullOrWhiteSpace(this.SelectedItem?.Title) ? null : $"{this.Title}：{this.SelectedItem.Title}";
                        break;
                    default:
                        break;
                }
            }

            return _result;
        }
        #endregion

        public void Clearup() {
            switch (this.FilterType) {
                case FilterType.TextBox:
                    this.Text = null;
                    break;
                case FilterType.Date:
                    this.DateType = DateType.Day;
                    this.SelectedDate = null;
                    this.StartDate = null;
                    this.EndDate = null;
                    break;
                case FilterType.ComboBox:
                    this.SelectedItem = null;
                    break;
                case FilterType.AutoCompleteTextBox:
                    this.SelectedItem = null;
                    break;
                default:
                    break;
            }
        }

        internal class OptionSuggestionProvider<T> : ISuggestionProvider {
            private IEnumerable<T> __itemsSource;
            private Func<T, bool> __predicate;

            public OptionSuggestionProvider(IEnumerable<T> itemsSource, Func<T, bool> predicate) {
                this.__itemsSource = itemsSource;
                this.__predicate = predicate;
            }

            public IEnumerable GetSuggestions(string filter, string paramIn) {
                if (string.IsNullOrWhiteSpace(filter))
                    return this.__itemsSource;
                else
                    return this.__itemsSource?.Where(item => __predicate?.Invoke(item) == true).ToArray();
            }
        }
    }

    public enum FilterType : byte {
        AutoCompleteTextBox,
        ComboBox,
        Date,
        TextBox
    }

    public enum DateType : byte {
        Day,
        Range
    }

    public enum OptionType {
        Key,
        keyID,
        Both
    }
}
