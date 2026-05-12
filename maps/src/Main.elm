module Main exposing (main)

import Browser
import Html exposing (Html, div, h1, p, text)
import Html.Attributes exposing (class)


type alias Model =
    {}


init : () -> ( Model, Cmd Msg )
init _ =
    ( {}, Cmd.none )


type Msg
    = NoOp


update : Msg -> Model -> ( Model, Cmd Msg )
update msg model =
    case msg of
        NoOp ->
            ( model, Cmd.none )


view : Model -> Browser.Document Msg
view _ =
    { title = "Elm MapLibre Demo"
    , body =
        [ div [ class "page" ]
            [ div [ class "hero" ]
                [ p [ class "eyebrow" ] [ text "Elm + MapLibre GL JS" ]
                , h1 [] [ text "Local raster tiles in a tiny Elm demo" ]
                , p [ class "intro" ]
                    [ text "This page is rendered by Elm, while MapLibre initializes in JavaScript against tiles served from /map/tiles." ]
                ]
            , div [ class "map-shell" ]
                [ div [ class "map-frame" ]
                    [ div [ class "map-canvas", Html.Attributes.id "map" ] [] ]
                ]
            ]
        ]
    }


subscriptions : Model -> Sub Msg
subscriptions _ =
    Sub.none


main : Program () Model Msg
main =
    Browser.document
        { init = init
        , update = update
        , view = view
        , subscriptions = subscriptions
        }
