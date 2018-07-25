using Newtonsoft.Json;
using System.Collections.Generic;
using System.Windows;
using System.Windows.Media;
using System.Xml;

namespace SPTest.Helper {
    public static class Utils {
        public static IEnumerable<T> GetVisualDescendants<T>(this DependencyObject pItem) where T : DependencyObject {
            for (int i = 0; i < VisualTreeHelper.GetChildrenCount(pItem); ++i) {
                DependencyObject child = VisualTreeHelper.GetChild(pItem, i);
                if (typeof(T) == (child.GetType())) {
                    yield return (T)child;
                }

                foreach (T descendant in GetVisualDescendants<T>(child)) {
                    yield return descendant;
                }
            }
        }

        public static IEnumerable<T> FindVisualChildren<T>(DependencyObject depObj) where T : DependencyObject {
            if (depObj != null) {
                for (int i = 0; i < VisualTreeHelper.GetChildrenCount(depObj); i++) {
                    DependencyObject child = VisualTreeHelper.GetChild(depObj, i);
                    if (child != null && child is T) {
                        yield return (T)child;
                    }

                    foreach (T childOfChild in FindVisualChildren<T>(child)) {
                        yield return childOfChild;
                    }
                }
            }
        }

        public static XmlDocument JsonToXML(string pParams) {
            XmlDocument _dc = new XmlDocument();
            if (!string.IsNullOrEmpty(pParams) && pParams != System.Environment.NewLine) {
                string _jsonWithRoot = string.Format("{{'root' : {0}}}", pParams);
                XmlDocument doc = (XmlDocument)JsonConvert.DeserializeXmlNode(_jsonWithRoot);
            }
            return _dc;
        }
    }
}
