# MONGO DEMO API

## Important: Configuration Required
**BEFORE STARTING**: This project requires personalized configuration. Please read `SETUP.md` for detailed setup instructions and required environment variables.

## Getting Started
These instructions will get you a copy of the project up and running on your local machine for development and testing purposes.
See deployment for notes on how to deploy the project on a live system.

Application URL in local development environment:
 * http://YOUR_LOCAL_DOMAIN - Application

### Prerequisites
* docker
* docker-compose
* make
* [docker-sync](https://blog.kovah.de/en/2019/docker-sync/) (macOS only)

### Nexus repo authentication
Create a nexus authentication file in your home folder
```bash
vim ~/.composer/auth.json

{
    "http-basic": {
        "YOUR_NEXUS_REPO_URL": {
            "username": "LDAP-Benutzername",
            "password": "LDAP-Passwort"
        }
    }
}

```
Set permission for the file ``~/.composer/auth.json``
```bash
chmod 0600 ~/.composer/auth.json
```

### Using Docker
#### Hostname definition

Put following lines  into /etc/hosts file
```bash
127.0.0.1  YOUR_LOCAL_DOMAIN
```

#### Create local configuration file  (optional)
Create docker/.env.local and project-data/app/.env.local files if you want to override default .env parameter (infrastructure and application) for your development environment
```bash
cp docker/.env.local.dist docker/.env.local
cp project-data/app/.env.local.dist project-data/app/.env.local
```
Change docker exposed port
* To change exposed port number edit the variables ``*_EXPOSE`` in the file ``docker\.env.local``
* Modified the file ``project-data/app/.env.local`` of your application

#### Create local composer file (optional)
Create project-data/app/composer.local.json file for your development environment
```bash
cp project-data/app/composer.local.json.dist project-data/app/composer.local.json
```

#### Checking running dockercontainers
Stop dockercontainers from other project before starting dockercontainers of this project, otherwise using ```docker/.env.local``` to change the exposed port. Use this command to show running dockercontainers and existing exposed port.

**Notice:** one exposed port number can not using twice.
```bash
docker ps
```

#### Starting docker and entering for installation
Build the dockers and install pimcore with DB within the docker
```bash
make app-build-start
```

For more information about possible commands call
```bash
make help
```


## Development

### Working with XDEBUG
* Activate enviroment variable **APACHE_XDEBUG_ENABLED=1** in the file docker/.env.local and restart the dockercontainers of this project
```bash
make app-restart
```
* Activate the PHP debug listener "Run -> Start Listening for PHP Debug Connections" in your PHPStorm
* Install and activate XDEBUG Extension in your browser
    * Chrome XDebug Extension: [Xdebug helper](https://chrome.google.com/webstore/detail/xdebug-helper/eadndfjplgieldjbigjakmdgkmoaaaoc?hl=en)
    * Firefox XDebug Extension: [Xdebug helper](https://addons.mozilla.org/en-US/firefox/addon/xdebug-helper-for-firefox/)
* Activate debug option "Run -> Break at first line in PHP scripts"
* Reload the page in the browser and return to PhpStorm. In the Incoming Connection From <Debugging Engine> dialog, select the path mappings so that PhpStorm can map the remote files on the web server to the local files in your project. **Notice:** Choose the option "Manually choose local file or project" and click the button "Accept"
* Deactivate debug option "Run -> Break at first line in PHP scripts"
* Add additional debug path mappings
    * Open the debug settings "File -> Settings" and select "Languages & Frameworks -> PHP -> Servers" in the Settings dialog
    * Add following path mappings
      * project-data/app <=> /var/www/html/current

**Notice:** [more information for using xdebug with phpstorm](https://www.jetbrains.com/help/phpstorm/zero-configuration-debugging.html)

### Create new module
Install modul [``wikimedia/composer-merge-plugin``](https://github.com/wikimedia/composer-merge-plugin)
```bash
make apache-shell 
composer require wikimedia/composer-merge-plugin:^2.0 --dev
exit
```

Add configuration for modul ``wikimedia/composer-merge-plugin`` in your ``composer.json``
```yaml
"extra": {
  "merge-plugin": {
    "include": [
      "composer.local.json"
    ],
    "recurse": true,
    "replace": true,
    "ignore-duplicates": false,
    "merge-dev": true,
    "merge-extra": false,
    "merge-extra-deep": false,
    "merge-scripts": false
  }
}
```

Create a new modul in the folder ``project-data/modules``
```bash
make apache-shell
mkdir -p ../modules/<your-module-folder>
cd ../modules/<your-module-folder>
composer init
exit
```

Extend  your ``project-data/app/composer.local.json`` with
```yaml
"require": {
  "<vendor-name>/<name-of-your-module>": "@dev"
}
```
and
```yaml
...
"repositories": [
  {
    "type": "path",
    "url": "../modules/*",
    "options": {
    "symlink": true
    }
  }
]
...
```

Update composer dependencies

__Notice:__ This step makes an update for all application dependencies in your composer.json
```bash
make app-component-update
```

### Add new module requirement
There are 3 methods to add new module requirement in your project for development and testing.

#### Add new module requirement from modules folder
Extend  your ``project-data/app/composer.local.json`` with
```yaml
"require": {
  "<vendor-name>/<name-of-your-module>": "@dev"
}
```
__Notice:__ The module folder with its source code must exists in the folder ``project-data/modules``. Use this method, if you only want to develop and test the new module requirement locally.

#### Add new module requirement from your dev composer repo
__Option 1:__ Extend  your ``project-data/app/composer.local.json`` with
```yaml
"require": {
  "<vendor-name><name-of-your-module>": "<versionnumber-in-dev-composer-repo>"
}
```
__Notice:__ Use this option 1, if you only want to test the new module requirement locally.


__Option 2:__ Extend  your ``project-data/app/composer.json`` with
```yaml
"require": {
  "<vendor-name>/<name-of-your-module>": "<versionnumber-in-dev-composer-repo>"
}
```
__Notice:__ Use this option 2, if you only want to test the new module requirement locally and in qat environment.

#### Add new module requirement from your prod composer repo
Extend  your ``project-data/app/composer.json`` with
```yaml
"require": {
  "<vendor-name>/<name-of-your-module>": "<versionnumber-in-prod-composer-repo>"
}
```

#### Add dependency module from git repo
Extend  your ``composer.local.json`` with
```yaml
  ...
"require": {
    "<vendor-name>/<name-of-your-module>": "@dev"
  }
  ...
```
and
```yaml
 ...
  "repositories": [
    {
      "type": "vcs",
      "url": "<ssh-git-url>"
    }
  ]
  ...
```


### Import database data for local testing

#### Loading test data
```
cd docker
make app-fixtures-load
```

#### Import database from qat - or uat - environment
Use your CI/CD pipeline to download db dump file and place the dump file in the folder `project-data/db`. Replace with your own pipeline URL.
__Notice__: name of the dumpfile should be the same like name of database.
```
cd docker
make app-db-import
```

#### Export database
Use this command to export your local database in sql dump file placed in `project-data/db`.
```
cd docker
make app-db-export
```


## Deployment

###  Feature Branch Deployment
This jenkins pipeline is used to deyploy a feature branch to review environment.

1. Start manually the jenkins pipeline "XXXX-API-DFB-CI-Pipeline" via Jenkins Blue Ocean.
2. Select the feature branch to deploy. Notice: There is a timeout for 60s. If the timeout is over and to branch is selected, the job stops automatically. 
3. If Pipeline is finished, then click on the stage "deploy info" and open the entry "print message" to show the deployed url.
4. Go to browser and open the deployed url. 
5. Jenkins sends a notification about the status of the pipeline execution.

### CI-Pipeline
Jenkins ci-pipeline is use for:

#### Testing source code
1. Jenkins ci-pipeline will be triggered by gitlab if
   * changes of source code are pushed in gitlab branch (feature/XXXX-, bugfix/XXX-, hotfix/XXX-, rc/vX.X.X-branch).
2. Unit tests und functional test will be executed.
3. Jenkins sends a notification about the status of the pipeline execution.

#### Deployment to qat environment
1. Jenkins ci-pipeline will be triggered by gitlab if
   * changes of source code are merged into develop branch.
   * changes of source code are pushed into develop branch.
2. Application Deployment to qat environment will be executed.
3. Jenkins sends a notification about the status of the pipeline execution.

__Post deployment step:__
* Database migrations will be executed __automatically__ by jenkins.

__Notice:__ 
* Merge into develop branch is only allowed if source code testing process is executed successfully.
* Deployment to qat environment can manually executed by starting the pipeline manually and then selecting the option (Git action: PUSH, Branch to build: develop)

#### Deployment to uat environment
1. Jenkins ci-pipeline will be triggered by gitlab.
	* new rc-branch is created from develop branch (Naming convention: rc/v<version-number> - rc/v1.0.1 ).
	* changes of source code are pushed into rc-branch.
2. Application rc-artifact will be created and uploaded into nexus artifact repo.
3. Application rc-artifact will be deployed on uat environment.
4. Jenkins sends a notification about the status of the pipeline execution.

__Post deployment step:__
* Database migrations have to execute __manually__.

__Notice:__
* Deployment to qat environment can manually executed by starting the pipeline manually and then selecting the option (Git action: PUSH, Branch to build: rc/vX.X.X)

#### Create an application artifact for production deployment
1. Merge rc-branch into master-branch and optionally into develop-branch.
2. Create a tag with the __same version-number__ of the rc-branch on master-branch in gitlab and write a release note for the created tag.
3. Jenkins ci-pipeline will be triggered by gitlab.
4. Application artifact will be created from the latest application rc-artifact und uploaded into nexus artifact repo.
5. Jenkins sends a notification about the status of the pipeline execution.
6. Delete rc-branch manually.

__Notice:__
* This process can manually executed by starting the pipeline manually and then selecting the option (Git action: TAG_PUSH, Tag to build: vX.X.X)

### CD-Pipeline
This jenkins pipeline is used to deyploy an application artifact from nexus artifact repo into prod environment or into uat environment.

1. Start manually the jenkins cd-pipeline via Jenkins Blue Ocean.
2. Select an application artifact and deployment environment. Notice: There is a timeout for 60s. If the timeout is over, the job stops automatically.
3. Jenkins sends a notification about the status of the pipeline execution.

__Post deployment step:__
* Database migrations have to execute __manually__.

__Notice:__
* You have to take a look on application shared resourced between releases (database, configuration files etc...) before you start the deployment.

### DB-DUMP-PIPELINE
This jenkins pipeline is used to download database dump, application data, application logs of the selected environment.

1. Start manually the jenkins db-dump-pipeline via Jenkins Blue Ocean.
2. Select the environment. Notice: There is a timeout for 60s. If the timeout is over, the job stops automatically.
3. If Pipeline is finished, then click the menu entry __Artifacts__ and download the content.


## Production

### Infrastructure for application
* See the files ``docker/.env`` and the subfolder of ``docker``

### Application parameters
See the file ``project-data/app/.env``

### Application cronjobs
See the file ``docker/apache-php/app-cron``

### Helpful application commands
1. Install package dependencies for prod environment:
    ```
    composer install --no-interaction --no-dev --prefer-dist --classmap-authoritative --optimize-autoloader
    ```

2. Warm up the application cache
    ```
    APP_ENV=prod APP_DEBUG=0 bin/console cache:warmup --no-interaction
    ```

3. Compare database schema with migrations
    ```
    bin/console doctrine:migrations:status
    ```

4. Execute database migrations:
    ```
    bin/console doctrine:migrations:migrate --no-interaction --allow-no-migration


## FAQ
1. Problem with composer install or composer update (macos only)
    * Set memory settings of docker to 8 GB under ``preferences -> resources -> memory``
