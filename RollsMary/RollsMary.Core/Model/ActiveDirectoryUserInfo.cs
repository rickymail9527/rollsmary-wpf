namespace RollsMary.Core.Model {

    public class ActiveDirectoryUserInfo
    {
        public string UserName
        {
            get;
            set;
        }

        public string AccountName
        {
            get;
            set;
        }

        public string FullName
        {
            get;
            set;
        }

        public string DistinguishedName
        {
            get;
            set;
        }

        public string DisplayName
        {
            get;
            set;
        }

        public string[] Groups
        {
            get;
            set;
        }

        public string[] EmailAddresses
        {
            get;
            set;
        }
    }
}