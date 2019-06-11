using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Globalization;
using System.Linq;
using System.Windows;
using System.Windows.Data;

namespace RollsMary.Share.Helper.Converters {
    public class CRMOptionConverter : Freezable, IValueConverter {
        public IEnumerable<Option> OptionLst {
            get { return (IEnumerable<Option>)this.GetValue(OptionLstProperty); }
            set { this.SetValue(OptionLstProperty, value); }
        }
        public static readonly DependencyProperty OptionLstProperty = DependencyProperty.Register("OptionLst", typeof(IEnumerable<Option>), typeof(CRMOptionConverter));

        protected override Freezable CreateInstanceCore() {
            return this;
        }

        public object Convert(object value, Type targetType, object parameter, CultureInfo culture) {
            var _key = value?.ToString();
            return this.OptionLst?.FirstOrDefault(item => item.Key == _key)?.Title;
        }

        public object ConvertBack(object value, Type targetType, object parameter, CultureInfo culture) {
            throw new NotImplementedException();
        }
    }
}
