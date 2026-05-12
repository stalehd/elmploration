module Pages.Reports exposing (Model, Msg, init, update, view)

import Html exposing (Html, button, div, h2, li, p, text, ul)
import Html.Attributes exposing (class)
import Html.Events exposing (onClick)


type alias Model =
    { selectedRange : Range
    }


type Range
    = Today
    | ThisWeek
    | ThisMonth


type Msg
    = SelectRange Range


init : Model
init =
    { selectedRange = ThisWeek
    }


update : Msg -> Model -> Model
update msg model =
    case msg of
        SelectRange range ->
            { model | selectedRange = range }


view : String -> Model -> Html Msg
view apiBaseUrl model =
    div [ class "panel" ]
        [ h2 [ class "panel__title" ] [ text "Reports" ]
        , p [ class "panel__body" ]
            [ text "This page keeps its own filter state, separate from the rest of the application." ]
        , div [ class "button-row" ]
            [ rangeButton model.selectedRange Today "Today"
            , rangeButton model.selectedRange ThisWeek "This week"
            , rangeButton model.selectedRange ThisMonth "This month"
            ]
        , ul [ class "summary-list" ]
            [ li [] [ text ("Selected range: " ++ rangeLabel model.selectedRange) ]
            , li [] [ text ("Suggested API endpoint: " ++ apiBaseUrl ++ "/reports?range=" ++ rangeQuery model.selectedRange) ]
            ]
        ]


rangeButton : Range -> Range -> String -> Html Msg
rangeButton activeRange range label =
    let
        buttonClass =
            if activeRange == range then
                "button"

            else
                "button button--secondary"
    in
    button [ class buttonClass, onClick (SelectRange range) ] [ text label ]


rangeLabel : Range -> String
rangeLabel range =
    case range of
        Today ->
            "Today"

        ThisWeek ->
            "This week"

        ThisMonth ->
            "This month"


rangeQuery : Range -> String
rangeQuery range =
    case range of
        Today ->
            "today"

        ThisWeek ->
            "week"

        ThisMonth ->
            "month"
