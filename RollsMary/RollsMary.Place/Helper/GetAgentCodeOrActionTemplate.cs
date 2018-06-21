using RollsMary.Place.PlaceService;
using System;
using System.Windows;
using System.Windows.Controls;

namespace RollsMary.Place.Helper {
    public class GetAgentCodeOrActionTemplate : DataTemplateSelector {

        public override DataTemplate SelectTemplate(object item, DependencyObject container) {
            FrameworkElement _element = container as FrameworkElement;
            GetOpenTranRequestDtlLstResult _itemContainer = item as GetOpenTranRequestDtlLstResult;

            try {
                if (_itemContainer != null) {
                    if (!string.IsNullOrEmpty(_itemContainer.wToAgentCodeIn)) {
                        return _element.FindResource("Template_AgentCode") as DataTemplate;
                    } else if (!string.IsNullOrEmpty(_itemContainer.wAction)) {
                        return _element.FindResource("Template_AgentCodeOrActionTo") as DataTemplate;
                    }
                }

                return _element.FindResource("DefaultTemplate") as DataTemplate;
            } catch (Exception _ex) {
                throw _ex;
            }
        }
    }
}
