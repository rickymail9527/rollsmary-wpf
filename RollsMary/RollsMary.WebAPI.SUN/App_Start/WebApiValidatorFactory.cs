using FluentValidation;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.Http;

namespace RollsMary.WebAPI.SUN.App_Start
{
    public class WebApiValidatorFactory : ValidatorFactoryBase
    {
        private readonly HttpConfiguration _configuration;

        public WebApiValidatorFactory(HttpConfiguration configuration)
        {
            _configuration = configuration;
        }

        public override IValidator CreateInstance(Type validatorType)
        {
            return _configuration.DependencyResolver.GetService(validatorType) as IValidator;
        }
    }
}