using System;

namespace RollsMary.Base.Model {

    public class NavigationItemModel {

        /// <summary>
        /// Title for this navigation
        /// </summary>
        public string Title { get; set; }

        /// <summary>
        /// Menu function representing the View for the ViewModel
        /// </summary>
        public string MenuFunctionCd { get; set; }

        /// <summary>
        /// Request model for refreshing the target page
        /// </summary>
        public object TargetRequestModel { get; set; }

        /// <summary>
        /// ViewModel type for getting the instance of target page
        /// </summary>
        public Type TargetViewModelType { get; set; }

        /// <summary>
        /// Type key of the target page view model
        /// </summary>
        public string TargetViewModelTypeKey { get; set; }

        /// <summary>
        /// Library name for loading the target page
        /// </summary>
        public string TargetLibraryName { get; set; }

        /// <summary>
        /// Namespace for loading the target page
        /// </summary>
        public string TargetNamespace { get; set; }
    }
}