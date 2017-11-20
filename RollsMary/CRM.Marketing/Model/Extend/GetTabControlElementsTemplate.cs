using System;
using System.Windows;
using System.Windows.Controls;

namespace CRM.Marketing.MarketingService {
    public class GetTabControlElementsTemplate : DataTemplateSelector {

        public override DataTemplate SelectTemplate(object item, DependencyObject container) {
            FrameworkElement _element = container as FrameworkElement;
            GetPreferenceOptionsLstResult _itemContainer = item as GetPreferenceOptionsLstResult;

            try {
                //Tab Control Templates
                if (_itemContainer.wIsTextInput == 'Y' && _itemContainer.wAcceptMultiple == 'N') {
                    return _element.FindResource("TextBoxTemplate") as DataTemplate;
                } else if (_itemContainer.wAcceptMultiple == 'Y') {
                    return _element.FindResource("CheckBoxTemplate") as DataTemplate;
                } else if (_itemContainer.wIsTextInput == 'N' && _itemContainer.wAcceptMultiple == 'N') {
                    return _element.FindResource("RadioButtonTemplate") as DataTemplate;
                }

                return _element.FindResource("DefaultTemplate") as DataTemplate;
            } catch (Exception ex) {
                throw ex;
            }
        }
    }

    public class GetCheckBoxOrRadioButtonTemplate : DataTemplateSelector {

        public override DataTemplate SelectTemplate(object item, DependencyObject container) {
            FrameworkElement _element = container as FrameworkElement;
            GetPreferenceOptionsLstResult _itemContainer = item as GetPreferenceOptionsLstResult;

            try {
                //Radio Button Templates
                if (_itemContainer.wIsOthers == 'Y' && _element.Name == "ListBoxContentForRadioButton") {
                    return _element.FindResource("RadioButtonwithTextBlockTemplate") as DataTemplate;
                } else if (_itemContainer.wIsOthers == 'N' && _element.Name == "ListBoxContentForRadioButton") {
                    return _element.FindResource("GeneralRadioButtonTemplate") as DataTemplate;
                    //Check Box Templates
                } else if (_itemContainer.wIsOthers == 'Y' && _element.Name == "ListBoxContentForCheckBox") {
                    return _element.FindResource("CheckBoxwithTextBlockTemplate") as DataTemplate;
                } else if (_itemContainer.wIsOthers == 'N' && _element.Name == "ListBoxContentForCheckBox") {
                    return _element.FindResource("GeneralCheckBoxTemplate") as DataTemplate;
                }

                return _element.FindResource("DefaultTemplate") as DataTemplate;
            } catch (Exception ex) {
                throw ex;
            }
        }
    }
}
