using Microstar.Navigator.MvvmSharp;
using RollsMary.Share.Models;
using System;
using System.Collections.ObjectModel;

namespace CRM.Booking.Model {
    public class FilterModel : MvvmObserver {
        public FilterModel(string key, FilterType filterType) {
            this.Name = key;
            this.FilterType = filterType;
        }

        public string Name { get; }
        public FilterType FilterType { get; }

        private bool __isManual;
        public bool IsManual {
            get { return __isManual; }
            set { this.SetValue(ref __isManual, value); }
        }

        private string __title;
        public string Title {
            get { return __title; }
            set { this.SetValue(ref __title, value); }
        }

        private string __text;
        public string Text {
            get { return __text; }
            set { this.SetValue(ref __text, value); }
        }

        private DateTime? __date;
        public DateTime? Date {
            get { return __date?.Date; }
            set { this.SetValue(ref __date, value?.Date); }
        }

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
                    _result = string.Format(this.StringFormat, this.Date?.ToString("yyyy-MM-dd"));
                    break;
                default:
                    break;
            }

            return _result;
        }
    }

    public enum FilterType : byte {
        TextBox,
        ComboBox,
        Date
    }
}
