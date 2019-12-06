using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Linq;
using System.Web;

// using System.Json;

namespace AcsFabric.Data {

    public class FilterInfo {
        public const string PAGE_KEY = "page";
        public const string PER_PAGE_KEY = "limit";
        public const string ORDER_BY_KEY = "orderby";
        public const string FILTER_KEY = "filter";

        private int _page = 0;
        private int _perPage = 0;
        private string _orderBy;
        private Dictionary<String, String> _extras;

        public FilterInfo()
            : this(null, null) {
        }

        public FilterInfo(string query)
            : this(query, null) {
        }

        public FilterInfo(List<ExtJs.Filter> filterlist) {
            _extras = new Dictionary<string, string>();
            foreach (var extjsFilter in filterlist) {
                _extras.Add(extjsFilter.property, extjsFilter.value);
            }
        }

        public FilterInfo(string query, string[] accepts) {
            _page = 0;
            _perPage = 0;
            _orderBy = null;
            _extras = new Dictionary<string, string>();

            if (String.IsNullOrEmpty(query))
                return;

            NameValueCollection nvc = HttpUtility.ParseQueryString(query);
            bool flag;
            string lowKey;
            foreach (string key in nvc.AllKeys) {
                lowKey = key.ToLower();
                if (lowKey == PAGE_KEY) {
                    flag = Int32.TryParse(nvc.Get(key), out _page);
                    if (!flag)
                        _page = 0;
                    nvc.Remove(key);
                }
                else if (lowKey == PER_PAGE_KEY) {
                    flag = Int32.TryParse(nvc.Get(key), out _perPage);
                    if (!flag)
                        _perPage = 0;
                    nvc.Remove(key);
                }
                else if (lowKey == ORDER_BY_KEY) {
                    _orderBy = nvc.Get(key);
                    nvc.Remove(key);
                }
                else if (lowKey == FILTER_KEY) {
                    this.ParseExtFilter(nvc.Get(key), accepts);
                    nvc.Remove(key);
                }
                else {
                    if (accepts == null || accepts.Any(p => p.Equals(lowKey, StringComparison.InvariantCultureIgnoreCase))) {
                        string str = nvc.Get(key);
                        if (!String.IsNullOrEmpty(str))
                            _extras.Add(lowKey, str);
                    }
                }
            }
        }

        /// TODO: Restructure filter info
        private void ParseExtFilter(String extFilter, string[] accepts) {
        }

        /// TODO: Restructure filter info
        /* Restructure later
        private void ParseExtFilter(String extFilter, string[] accepts)
        {
            try
            {
                JsonValue input = JsonValue.Parse(extFilter);
                List<ExtJs.Filter> filterlist = input.ReadAsType<List<ExtJs.Filter>>(null);
                foreach (var extjsFilter in filterlist)
                {
                    if (!String.IsNullOrEmpty(extjsFilter.value) &&
                    (accepts == null || accepts.Any(p => p.Equals(extjsFilter.property, StringComparison.InvariantCultureIgnoreCase))))
                    {
                        _extras.Add(extjsFilter.property, extjsFilter.value);
                    }
                }
            }
            catch (Exception)
            {
            }
        }
        */

        public int Page { get { return _page; } }

        public int PerPage { get { return _perPage; } }

        public string OrderBy { get { return _orderBy; } }

        //all keys are in lower case
        public Dictionary<String, String> Extras { get { return _extras; } }
    }
}