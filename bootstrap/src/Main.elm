module Main exposing (main)

import Browser
import Browser.Navigation as Nav
import Html exposing (Html, a, article, code, div, footer, h1, h2, header, li, main_, nav, ol, p, section, span, text, ul)
import Html.Attributes exposing (class, href)
import Json.Decode as Decode
import Pages.Home as Home
import Pages.Reports as Reports
import Route exposing (Route)
import Url exposing (Url)


type alias Flags =
    { apiBaseUrl : String
    }


type alias Model =
    { key : Nav.Key
    , url : Url
    , route : Route
    , apiBaseUrl : String
    , home : Home.Model
    , reports : Reports.Model
    }


type Msg
    = LinkClicked Browser.UrlRequest
    | UrlChanged Url
    | HomeMsg Home.Msg
    | ReportsMsg Reports.Msg


main : Program Decode.Value Model Msg
main =
    Browser.application
        { init = init
        , view = view
        , update = update
        , subscriptions = \_ -> Sub.none
        , onUrlRequest = LinkClicked
        , onUrlChange = UrlChanged
        }


init : Decode.Value -> Url -> Nav.Key -> ( Model, Cmd Msg )
init flags url key =
    let
        decodedFlags =
            Decode.decodeValue flagsDecoder flags
                |> Result.withDefault { apiBaseUrl = "/api" }
    in
    ( { key = key
      , url = url
      , route = Route.fromUrl url
      , apiBaseUrl = decodedFlags.apiBaseUrl
      , home = Home.init
      , reports = Reports.init
      }
    , Cmd.none
    )


flagsDecoder : Decode.Decoder Flags
flagsDecoder =
    Decode.map Flags
        (Decode.field "apiBaseUrl" Decode.string)


update : Msg -> Model -> ( Model, Cmd Msg )
update msg model =
    case msg of
        LinkClicked urlRequest ->
            case urlRequest of
                Browser.Internal url ->
                    ( model, Nav.pushUrl model.key (Url.toString url) )

                Browser.External url ->
                    ( model, Nav.load url )

        UrlChanged url ->
            ( { model
                | url = url
                , route = Route.fromUrl url
              }
            , Cmd.none
            )

        HomeMsg subMsg ->
            let
                updatedHome =
                    Home.update subMsg model.home
            in
            ( { model | home = updatedHome }, Cmd.none )

        ReportsMsg subMsg ->
            let
                updatedReports =
                    Reports.update subMsg model.reports
            in
            ( { model | reports = updatedReports }, Cmd.none )


view : Model -> Browser.Document Msg
view model =
    { title = pageTitle model.route
    , body =
        [ div []
            [ docsView
            , div [ class "shell" ]
                [ header [ class "hero" ]
                    [ div [ class "hero__inner" ]
                        [ span [ class "eyebrow" ] [ text "Elm single-page application" ]
                        , h1 [ class "hero__title" ] [ text "Elm Bootstrap" ]
                        , p [ class "hero__copy" ]
                            [ text "A small SPA scaffold with page-local models, a development server, and environment-specific API configuration." ]
                        ]
                    ]
                , nav [ class "topnav" ]
                    [ ul [ class "topnav__list" ]
                        [ navItem model.route Route.Home "Home"
                        , navItem model.route Route.Reports "Reports"
                        ]
                    ]
                , main_ [ class "page" ]
                    [ pageView model ]
                , footer [ class "footer" ]
                    [ p []
                        [ text "Active API base URL: "
                        , span [ class "code-pill" ] [ text model.apiBaseUrl ]
                        ]
                    ]
                ]
            ]
        ]
    }


pageTitle : Route -> String
pageTitle route =
    case route of
        Route.Home ->
            "Elm Bootstrap | Home"

        Route.Reports ->
            "Elm Bootstrap | Reports"

        Route.NotFound ->
            "Elm Bootstrap | Not Found"


pageView : Model -> Html Msg
pageView model =
    case model.route of
        Route.Home ->
            Html.map HomeMsg (Home.view model.apiBaseUrl model.home)

        Route.Reports ->
            Html.map ReportsMsg (Reports.view model.apiBaseUrl model.reports)

        Route.NotFound ->
            div [ class "panel" ]
                [ h1 [ class "panel__title" ] [ text "Page not found" ]
                , p [ class "panel__body" ] [ text "Try one of the navigation links above." ]
                , a [ class "button", href (Route.toPath Route.Home) ] [ text "Go to home" ]
                ]


docsView : Html Msg
docsView =
    div [ class "bootstrap-docs" ]
        [ section [ class "docs-panel" ]
            [ p [ class "docs-kicker" ] [ text "Project guide" ]
            , h1 [ class "docs-title" ] [ text "How this Elm bootstrap is put together" ]
            , p [ class "docs-copy" ]
                [ text "This page is rendered by "
                , code [] [ text "src/Main.elm" ]
                , text ". The build pipeline in "
                , code [] [ text "scripts/build.mjs" ]
                , text " compiles Elm with "
                , code [] [ text "elm make" ]
                , text ", merges every file from "
                , code [] [ text "src/styles/" ]
                , text " into one stylesheet, and writes the final "
                , code [] [ text "index.html" ]
                , text ". Production builds also minify "
                , code [] [ text "elm.js" ]
                , text " with "
                , code [] [ text "uglifyjs" ]
                , text "."
                ]
            ]
        , section [ class "docs-grid" ]
            [ article [ class "docs-card" ]
                [ h2 [ class "docs-heading" ] [ text "Build system" ]
                , ul [ class "docs-list" ]
                    [ li []
                        [ code [] [ text "npm run dev" ]
                        , text " starts "
                        , code [] [ text "scripts/dev-server.mjs" ]
                        , text " and builds a debug version of the app."
                        ]
                    , li [] [ text "The dev server watches src/ and scripts/, rebuilds automatically, and triggers live reload after successful builds." ]
                    , li []
                        [ code [] [ text "npm run build" ]
                        , text " creates the release output in "
                        , code [] [ text "dist/" ]
                        , text " as "
                        , code [] [ text "index.html" ]
                        , text ", "
                        , code [] [ text "elm.js" ]
                        , text ", and "
                        , code [] [ text "styles.css" ]
                        , text "."
                        ]
                    , li []
                        [ text "Elm receives the API base URL through flags, so development uses "
                        , code [] [ text "http://localhost:8000/api" ]
                        , text " and production uses "
                        , code [] [ text "/api" ]
                        , text "."
                        ]
                    ]
                ]
            , article [ class "docs-card" ]
                [ h2 [ class "docs-heading" ] [ text "Page structure" ]
                , ul [ class "docs-list" ]
                    [ li []
                        [ code [] [ text "src/Main.elm" ]
                        , text " owns the top-level application model, routing, shared configuration, and page selection."
                        ]
                    , li []
                        [ code [] [ text "src/Route.elm" ]
                        , text " translates browser URLs into route values and route values back into paths."
                        ]
                    , li []
                        [ text "Each page module in "
                        , code [] [ text "src/Pages/" ]
                        , text " exposes its own "
                        , code [] [ text "Model" ]
                        , text ", "
                        , code [] [ text "Msg" ]
                        , text ", "
                        , code [] [ text "init" ]
                        , text ", "
                        , code [] [ text "update" ]
                        , text ", and "
                        , code [] [ text "view" ]
                        , text "."
                        ]
                    , li [] [ text "The document body is rendered by Elm, so the guide and the running SPA stay in one consistent view tree." ]
                    ]
                ]
            , article [ class "docs-card" ]
                [ h2 [ class "docs-heading" ] [ text "Event flow" ]
                , ol [ class "docs-list docs-list--numbered" ]
                    [ li []
                        [ code [] [ text "Elm.Main.init" ]
                        , text " starts the app with the current URL and the configured API base URL."
                        ]
                    , li []
                        [ code [] [ text "Main.update" ]
                        , text " handles top-level messages like navigation and delegates page-specific messages to the active page module."
                        ]
                    , li [] [ text "Page modules update only their own model, which keeps state changes easy to reason about and debug." ]
                    , li [] [ text "After every update, Elm re-renders the view, and in development the dev server reloads the page whenever source changes rebuild successfully." ]
                    ]
                ]
            , article [ class "docs-card" ]
                [ h2 [ class "docs-heading" ] [ text "Adding a new page" ]
                , ol [ class "docs-list docs-list--numbered" ]
                    [ li []
                        [ text "Create a new module in "
                        , code [] [ text "src/Pages/" ]
                        , text " that exposes "
                        , code [] [ text "Model" ]
                        , text ", "
                        , code [] [ text "Msg" ]
                        , text ", "
                        , code [] [ text "init" ]
                        , text ", "
                        , code [] [ text "update" ]
                        , text ", and "
                        , code [] [ text "view" ]
                        , text "."
                        ]
                    , li []
                        [ text "Add a new route constructor in "
                        , code [] [ text "src/Route.elm" ]
                        , text ", update the parser, and give it a path in "
                        , code [] [ text "toPath" ]
                        , text "."
                        ]
                    , li []
                        [ text "Import the page module in "
                        , code [] [ text "src/Main.elm" ]
                        , text ", add its model to the main model, add a top-level message wrapper, and delegate in "
                        , code [] [ text "update" ]
                        , text "."
                        ]
                    , li [] [ text "Extend pageView, navigation, and the document title logic so the page becomes reachable and visible." ]
                    ]
                ]
            ]
        ]


navItem : Route -> Route -> String -> Html Msg
navItem currentRoute targetRoute label =
    let
        itemClass =
            if currentRoute == targetRoute then
                "topnav__link topnav__link--active"

            else
                "topnav__link"
    in
    li []
        [ a [ class itemClass, href (Route.toPath targetRoute) ] [ text label ] ]
