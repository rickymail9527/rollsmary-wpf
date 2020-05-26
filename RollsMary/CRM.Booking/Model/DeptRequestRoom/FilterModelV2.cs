using System;
using System.Collections.ObjectModel;
using System.Linq;
using Microstar.Navigator.MvvmSharp;
using RollsMary.Share.Models;

namespace CRM.Booking.Model {
    public class FilterModelV2 : MvvmObserver {
        public FilterModelV2(string name, FilterTypeV2 filterType, int sort) {
            this.Name = name;
            this.FilterTypeV2 = filterType;
            this.Sort = sort;
        }

        public bool IsNull => string.IsNullOrWhiteSpace(this.ToString());

        // 是否忽略此條件
        public bool Inorge { get; set; }

        // Filter名稱
        public string Name { get; }
        // Filter類型
        public FilterTypeV2 FilterTypeV2 { get; }

        public int Sort { get; }

        // Filter是系統默認，還是Usr自選
        private bool __isManual;
        public bool IsManual {
            get { return __isManual; }
            set { this.SetValue(ref __isManual, value); }
        }

        private bool __isEnabled = true;
        public bool IsEnabled {
            get { return __isEnabled; }
            set { this.SetValue(ref __isEnabled, value); }
        }

        // Filter名稱
        private string __title;
        public string Title {
            get { return __title; }
            set { this.SetValue(ref __title, value); }
        }

        // 是否允許為空
        private bool __allowNull;
        public bool AllowNull {
            get { return __allowNull; }
            set { this.SetValue(ref __allowNull, value); }
        }

        #region TextBox
        private string __text;
        public string Text {
            get { return __text; }
            set { this.SetValue(ref __text, value); }
        }
        #endregion

        #region DatePicker
        private DateTypeV2 __dateType;
        public DateTypeV2 DateType {
            get { return __dateType; }
            set { this.SetValue(ref __dateType, value); }
        }

        private DateTime? __selectedDate;
        public DateTime? SelectedDate {
            get { return __selectedDate?.Date; }
            set { this.SetValue(ref __selectedDate, value?.Date); }
        }

        private DateTime? __startDate;
        public DateTime? StartDate {
            get { return __startDate; }
            set {
                this.SetValue(ref __startDate, value);
                if (value.HasValue && this.EndDate.HasValue) {
                    if (this.EndDate.Value < value.Value) {
                        this.EndDate = value.Value;
                    }
                }
            }
        }

        private DateTime? __endDate;
        public DateTime? EndDate {
            get { return __endDate; }
            set {
                this.SetValue(ref __endDate, value);
                if (value.HasValue) {
                    if (this.StartDate.GetValueOrDefault() > value.Value) {
                        this.StartDate = value.Value;
                    }
                }
            }
        }
        #endregion

        #region ComboBox
        public OptionType OptionType { get; set; }

        private Option __selectedItem;
        public Option SelectedItem {
            get { return __selectedItem; }
            set { this.SetValue(ref __selectedItem, value); }
        }

        private ReadOnlyCollection<Option> __itemLst;
        public ReadOnlyCollection<Option> ItemLst {
            get { return __itemLst; }
            set { this.SetValue(ref __itemLst, value); }
        }
        #endregion

        #region MultiComboBox
        private ObservableCollection<Option> __selectedItems = new ObservableCollection<Option>();
        public ObservableCollection<Option> SelectedItems {
            get { return __selectedItems; }
            set { this.SetValue(ref __selectedItems, value); }
        }
        #endregion

        #region AutoCompletedTextBox
        public event Action<FilterModelV2> LostFocus;

        private bool __isKeyVisible = true;
        public bool IsKeyVisible {
            get { return __isKeyVisible; }
            set { this.SetValue(ref __isKeyVisible, value); }
        }
        #endregion

        #region Override ToString
        public string StringFormat { get; set; }

        public override string ToString() {
            string _result = string.Empty;
            if (!Inorge) {
                switch (this.FilterTypeV2) {
                    case FilterTypeV2.TextBox:
                        _result = string.IsNullOrWhiteSpace(this.Text) ? null : string.Format(this.StringFormat, this.Text);
                        break;
                    case FilterTypeV2.ComboBox:
                        _result = string.IsNullOrWhiteSpace(this.SelectedItem?.Key) ? null : string.Format(this.StringFormat, this.OptionType == OptionType.Key ? this.SelectedItem?.Key : this.SelectedItem?.KeyID.ToString());
                        break;
                    case FilterTypeV2.Date:
                        string dateFormat = "yyyy-MM-dd";
                        if (this.DateType == DateTypeV2.Day)
                            _result = this.SelectedDate == null ? null : string.Format(this.StringFormat, this.SelectedDate?.ToString(dateFormat));
                        else if (this.DateType == DateTypeV2.Range)
                            _result = this.StartDate == null && this.EndDate == null ? null : string.Format(this.StringFormat, this.StartDate?.ToString(dateFormat), this.EndDate?.ToString(dateFormat));
                        break;
                    case FilterTypeV2.AutoCompleteTextBox:
                    case FilterTypeV2.StaffAutoCompleteTextBox:
                        _result = string.IsNullOrWhiteSpace(this.SelectedItem?.Key) ? null : string.Format(this.StringFormat, this.OptionType == OptionType.Key ? this.SelectedItem?.Key : this.SelectedItem?.KeyID.ToString());
                        break;
                    default:
                        break;
                }
            }

            return _result;
        }
        #endregion

        public void SelectedItemChanged(string text) {
            if (!string.IsNullOrWhiteSpace(text)) {
                if (this.SelectedItem == null)
                    this.SelectedItem = this.ItemLst?.FirstOrDefault(item => string.Compare(item.Key, text, true) == 0 || string.Compare(item.Title, text, true) == 0);
                else {
                    //var selectedItem = this.ItemLst?.FirstOrDefault(item => string.Compare(item.Key, text, true) == 0);
                    //if (selectedItem == null)
                    //    selectedItem = this.ItemLst?.FirstOrDefault(item => string.Compare(item.Title, text, true) == 0);

                    //this.SelectedItem = selectedItem;
                }
            }

            this.LostFocus?.Invoke(this);
        }

        public void Clearup() {
            switch (this.FilterTypeV2) {
                case FilterTypeV2.TextBox:
                    this.Text = null;
                    break;
                case FilterTypeV2.Date:
                    this.DateType = DateTypeV2.Day;
                    this.SelectedDate = null;
                    this.StartDate = null;
                    this.EndDate = null;
                    break;
                case FilterTypeV2.ComboBox:
                    this.SelectedItem = null;
                    break;
                case FilterTypeV2.AutoCompleteTextBox:
                    this.SelectedItem = null;
                    break;
                default:
                    break;
            }
        }
    }

    public enum FilterTypeV2 : byte {
        TextBox,
        ComboBox,
        MultiComboBox,
        Date,
        AutoCompleteTextBox,
        StaffAutoCompleteTextBox
    }

    public enum DateTypeV2 : byte {
        Day,
        Range
    }

    public enum OptionTypeV2 {
        Key,
        keyID,
        Both
    }
}
