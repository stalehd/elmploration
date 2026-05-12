module Page1 exposing (Model, Msg(..), init, update, view)

import Html exposing (Html, button, div, h2, li, p, text, ul)
import Html.Attributes exposing (style)
import Html.Events exposing (onClick)


type alias Model =
    { counter : Int
    , events : List String
    }


type Msg
    = Increment
    | TextEntered String


init : Model
init =
    { counter = 0
    , events = []
    }


update : Msg -> Model -> Model
update msg model =
    case msg of
        Increment ->
            let
                nextCounter =
                    model.counter + 1
            in
            { model
                | counter = nextCounter
                , events = ("Incremented to " ++ String.fromInt nextCounter) :: model.events
            }

        TextEntered value ->
            { model | events = ("Text entered: " ++ value) :: model.events }


view : Model -> Html Msg
view model =
    div
        [ style "border" "1px solid #ddd"
        , style "padding" "1rem"
        , style "border-radius" "0.5rem"
        ]
        [ h2 [ style "margin-top" "0" ] [ text "page1" ]
        , p [] [ text ("Counter: " ++ String.fromInt model.counter) ]
        , button
            [ onClick Increment
            , style "padding" "0.5rem 0.75rem"
            , style "cursor" "pointer"
            ]
            [ text "Increment" ]
        , h2 [ style "margin-top" "1.5rem" ] [ text "Events" ]
        , viewEventLog model.events
        ]


viewEventLog : List String -> Html msg
viewEventLog eventLog =
    if List.isEmpty eventLog then
        p [] [ text "No events yet." ]

    else
        ul []
            (List.map (\entry -> li [] [ text entry ]) eventLog)
