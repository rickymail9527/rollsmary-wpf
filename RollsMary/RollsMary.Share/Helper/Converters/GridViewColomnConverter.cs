using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.ComponentModel;
using System.Globalization;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Data;

namespace RollsMary.Share.Helper.Converters {
    public sealed class GridViewColomnConverter : IValueConverter {
        public object Convert(object value, Type targetType, object parameter, CultureInfo culture) {
            var _fieldLst = value as List<FieldModel>;
            if (_fieldLst != null) {
                var grdiView = new GridView();
                foreach (FieldModel _fm in _fieldLst) {
                    var binding = new Binding(_fm.ID);
                    if (string.IsNullOrEmpty(_fm.DataTemplate_Name)) {
                        grdiView.Columns.Add(new GridViewColumn { Header = _fm.Name, DisplayMemberBinding = binding });
                    } else {
                        switch (_fm.DataTemplate_Name) {
                            case "Template_wMessage":
                                grdiView.Columns.Add(new GridViewColumn { Header = _fm.Name, CellTemplate = Application.Current.FindResource("Template_wMessage") as DataTemplate });
                                break;
                            default:
                                break;
                        }
                    }                    
                }
                return grdiView;
            }
            return Binding.DoNothing;
        }

        public object ConvertBack(object value, Type targetType, object parameter, CultureInfo culture) {
            throw new NotSupportedException();
        }
    }

    
}