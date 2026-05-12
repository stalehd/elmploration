module Pages.Home exposing (Model, Msg, init, update, view)

import Html exposing (Html, button, div, h2, p, text)
import Html.Attributes exposing (class)
import Html.Events exposing (onClick)


type alias Model =
    { clickCount : Int
    }


type Msg
    = Increment
    | Reset


init : Model
init =
    { clickCount = 0
    }


update : Msg -> Model -> Model
update msg model =
    case msg of
        Increment ->
            { model | clickCount = model.clickCount + 1 }

        Reset ->
            { model | clickCount = 0 }


view : String -> Model -> Html Msg
view apiBaseUrl model =
    div [ class "panel" ]
        [ h2 [ class "panel__title" ] [ text "Home" ]
        , p [ class "panel__body" ]
            [ text "This page owns a simple counter to make page-local updates easy to follow while debugging." ]
        , div [ class "metric" ]
            [ p [ class "metric__label" ] [ text "Counter value" ]
            , p [ class "metric__value" ] [ text (String.fromInt model.clickCount) ]
            ]
        , div [ class "button-row" ]
            [ button [ class "button", onClick Increment ] [ text "Increment" ]
            , button [ class "button button--secondary", onClick Reset ] [ text "Reset" ]
            ]
        , p [ class "inline-note" ]
            [ text ("Development and production can point to different APIs. This build is using " ++ apiBaseUrl ++ ".") ]
        ]
