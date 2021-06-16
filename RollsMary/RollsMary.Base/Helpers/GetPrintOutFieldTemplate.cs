using RollsMary.Base.BaseService;
using System;
using System.Windows;
using System.Windows.Controls;

namespace RollsMary.Base.Helpers {
    public class GetPrintOutFieldTemplate : DataTemplateSelector {
        public override DataTemplate SelectTemplate(object item, DependencyObject container) {
            FrameworkElement _element = container as FrameworkElement;
            PrintoutAlignTypesRt _itemContainer = item as PrintoutAlignTypesRt;

            try {
                if (_itemContainer.key == "IsPrintoutCheckBox") {
                    return _element.FindResource("PrintOutCheckBoxTemplate") as DataTemplate;
                }

                return _element.FindResource("DefaultTemplate") as DataTemplate;
            } catch (Exception ex) {
                throw ex;
            }


        }
    }
}
