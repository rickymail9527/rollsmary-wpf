using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Data;

namespace RollsMary.Base.Helpers {
    public static class BindingEvaluator {
        public static object GetValue(string path, object source = null, string converter = null, string param = null, string format = null) {
            Binding binding = new Binding(path);
            binding.Mode = BindingMode.OneTime;
            if (source != null) {
                binding.Source = source;
            }
            if (!String.IsNullOrWhiteSpace(converter)) {
                binding.Converter = Application.Current.Resources[converter] as IValueConverter;
                if (!String.IsNullOrWhiteSpace(param)) {
                    binding.ConverterParameter = param;
                }
            }
            
            BindingOperations.SetBinding(_dummy, Dummy.ValueProperty, binding);
            
            if (!String.IsNullOrWhiteSpace(format)) {
                //binding.StringFormat = format; not work...
                return String.Format("{0:" + format + "}", (_dummy.GetValue(Dummy.ValueProperty) ?? ""));
            }
            else {
                return _dummy.GetValue(Dummy.ValueProperty);
            }
        }

        private static readonly Dummy _dummy = new Dummy();

        private class Dummy : DependencyObject {
            public static readonly DependencyProperty ValueProperty =
                DependencyProperty.Register("Value", typeof(object), typeof(Dummy), new UIPropertyMetadata(null));
        }
    }
}
