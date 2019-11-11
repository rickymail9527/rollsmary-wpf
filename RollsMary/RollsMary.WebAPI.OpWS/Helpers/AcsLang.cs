using System;
using System.Globalization;
using System.Resources;
using System.Threading;

namespace RollsMary.WebAPI.OpWS.Helpers {
    public class AcsLang {
        /// <summary>
        /// The Resource Manager loads the resources out of the executing assembly (and the XAP File where there are embedded)
        /// </summary>
        private static readonly ResourceManager resourceManager =
            new ResourceManager("RollsMary.Ops.Api.Resources.Lang",
                                System.Reflection.Assembly.GetExecutingAssembly());

        /// <summary>
        /// Use this property to specify the culture
        /// </summary>
        private static CultureInfo uiCulture = Thread.CurrentThread.CurrentUICulture;

        public static CultureInfo UiCulture {
            get { return uiCulture; }
            set { uiCulture = value; }
        }

        /// <summary>
        /// This method returns the localized string of the given resource.
        /// </summary>
        public string Get(string resource, CultureInfo pUiCulture) {
            return resourceManager.GetString(resource, pUiCulture);
        }

        #region IValueConverter Members

        /// <summary>
        /// This method is used to bind the silverlight component to the resource.
        /// </summary>
        public object Convert(object value, Type targetType, object parameter, CultureInfo culture) {
            var reader = (AcsLang)value;
            return reader.Get((string)parameter, culture);
        }

        public object ConvertBack(object value, Type targetType, object parameter, CultureInfo culture) {
            // ConvertBack is not used, because the Localization is only a One Way binding
            throw new NotImplementedException();
        }

        #endregion IValueConverter Members
    }
}