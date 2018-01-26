using Microstar.Navigator.MvvmSharp;
using RollsMary.Share.Models;
using System;
using System.Collections.ObjectModel;

namespace CRM.Booking.Model {
    public class FilterModel : MvvmObserver {
        public FilterModel(string name, FilterType filterType) {
            this.Name = name;
            this.FilterType = filterType;
        }

        // Filter名稱
        public string Name { get; }
        // Filter類型
        public FilterType FilterType { get; }

        // Filter是系統默認，還是Usr自選
        private bool __isManual;
        public bool IsManual {
            get { return __isManual; }
            set { this.SetValue(ref __isManual, value); }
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
        private DateType __dateType;
        public DateType DateType {
            get { return __dateType; }
            set { this.SetValue(ref __dateType, value); }
        }

        private DateTime? __selectedDate = DateTime.Today;
        public DateTime? SelectedDate {
            get { return __selectedDate?.Date; }
            set { this.SetValue(ref __selectedDate, value?.Date); }
        }

        private DateTime? __startDate;
        public DateTime? StartDate {
            get { return __startDate; }
            set { this.SetValue(ref __startDate, value); }
        }

        private DateTime? __endDate;
        public DateTime? EndDate {
            get { return __endDate; }
            set { this.SetValue(ref __endDate, value); }
        }
        #endregion

        #region ComboBox
        private Option __selectedItem;
        public Option SelectedItem {
            get { return __selectedItem; }
            set { this.SetValue(ref __selectedItem, value); }
        }

        private ObservableCollection<Option> __itemLst;
        public ObservableCollection<Option> ItemLst {
            get { return __itemLst; }
            set { this.SetValue(ref __itemLst, value); }
        }
        #endregion

        #region Override ToString
        public string StringFormat { get; set; }

        public override string ToString() {
            string _result = string.Empty;
            switch (this.FilterType) {
                case FilterType.TextBox:
                    _result = string.Format(this.StringFormat, this.Text);
                    break;
                case FilterType.ComboBox:
                    _result = string.Format(this.StringFormat, this.SelectedItem?.Key);
                    break;
                case FilterType.Date:
                    string dateFormat = "yyyy-MM-dd";
                    _result = this.DateType == DateType.Day ? string.Format(this.StringFormat, this.SelectedDate?.ToString(dateFormat)) : string.Format(this.StringFormat, string.Empty);
                    break;
                default:
                    break;
            }

            return _result;
        }
        #endregion
    }

    public enum FilterType : byte {
        TextBox,
        ComboBox,
        Date
    }

    public enum DateType : byte {
        Day,
        Range
    }
}
